;
; @file enemy.asm
; @author George Gordon and Gideon Kobea
; @date 11/20/2025
; @brief function to initialize an enemy sprite randomly and a function to move the sprite downward constantly.
;

include "src/utils.inc"
include "src/hardware.inc"
include "src/wram.inc"
include "src/random.inc"
if !DEF(ENEMIES_INC)
def ENEMIES_INC equ 1

;Enemy Sprite Constants
def ENEMY_SPRITE_0                  equ (_OAMRAM + 4)
def ENEMY_FIXED_X_0                 equ 83
def ENEMY_START_Y_0                 equ 10
def ENEMY_TILEID_0                  equ 4
def ENEMY_FLAGS                     equ 0

def ENEMY_SPRITE_1                  equ (_OAMRAM + 8)
def ENEMY_FIXED_X_1                 equ 59
def ENEMY_START_Y_1                 equ 0
def ENEMY_TILEID_1                  equ 6

def ENEMY_SPRITE_2                  equ (_OAMRAM + 12)
def ENEMY_FIXED_X_2                 equ 106
def ENEMY_START_Y_2                 equ 20
def ENEMY_TILEID_2                  equ 2

macro InitEnemyRandom
    RANDOM_X
    ld [(\1 + OAMA_X)], a
    copy [(\1 + OAMA_Y)], \3
    copy [(\1 + OAMA_TILEID)], \4
    copy [(\1 + OAMA_FLAGS)], ENEMY_FLAGS
endm


macro InitEnemyFixed
    copy [(\1 + OAMA_X)], \2
    copy [(\1 + OAMA_Y)], \3
    copy [(\1 + OAMA_TILEID)], \4
    copy [(\1 + OAMA_FLAGS)], ENEMY_FLAGS
endm


macro UpdateEnemyRandom

    ld a, [(\1 + OAMA_Y)]
    add a, \3
    ld [(\1 + OAMA_Y)], a

    cp SCORE_DISPLAY_HEIGHT
    jr c, .done_move\@

        ld a, \2
        ld [(\1 + OAMA_Y)], a
        RANDOM_X
        ld [(\1 + OAMA_X)], a

.done_move\@
endm

macro UpdateEnemyFixed
    ld a, [(\1 + OAMA_Y)]
    add a, \3
    ld [(\1 + OAMA_Y)], a

    cp SCORE_DISPLAY_HEIGHT
    jr c, .done_move\@

        ld a, \2
        ld [(\1 + OAMA_Y)], a
        ld a, \4
        ld [(\1 + OAMA_X)], a

.done_move\@
endm

macro UpdateEnemyDiagonal

    ; \1: address of the sprite's OAM
    ; \2: initial Y position
    ; \3: speed 

    jr z, .done_move\@

        ld a, [(\1 + OAMA_Y)]
        add a, \3
        ld [(\1 + OAMA_Y)], a

        ld a, [(\1 + OAMA_FLAGS)] 
        and OAMF_DIRECTION_LEFT  
        jr nz, .move_left_and_check\@ 

.move_right_and_check\@

        ld hl, (\1 + OAMA_X)
        inc [hl]          
        ld a, [hl]
        cp PLAYER_RIGHT_MAX
        jr c, .check_screen_wrap\@
        jr .flip_direction\@     

.move_left_and_check\@
        ld hl, (\1 + OAMA_X)
        dec [hl]
        ld a, [hl]
        cp PLAYER_LEFT_MIN
        jr nc, .check_screen_wrap\@

.flip_direction\@

        ld hl, (\1 + OAMA_FLAGS)
        ld a, [hl]   
        xor OAMF_DIRECTION_LEFT    
        ld [hl], a            

.check_screen_wrap\@
        ld a, [(\1 + OAMA_Y)]
        cp SCORE_DISPLAY_HEIGHT
        jr c, .done_move\@

            ld a, \2
            ld [(\1 + OAMA_Y)], a

.done_move\@
endm

endc



