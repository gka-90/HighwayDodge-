;
; @file enemy.asm
; @author George Gordon and Gideon Kobea
; @date 11/06/2025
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
    ld a, [GAME_LEVEL]
    ld b, a
    ld a, \3
    sub a, b
    ld b, a

    ld a, [GAME_TIMER_LOWER]
    and b
    cp 0
    jr z, .done_move\@

        ld a, [(\1 + OAMA_Y)]
        inc a
        ld [(\1 + OAMA_Y)], a

        cp SCORE_DISPLAY_HEIGHT
        jr nz, .done_move\@

            ld a, \2
            ld [(\1 + OAMA_Y)], a
            RANDOM_X
            ld [(\1 + OAMA_X)], a

.done_move\@
endm

macro UpdateEnemyFixed
    ld a, [GAME_LEVEL]
    ld b, a
    ld a, \3
    sub a, b
    ld b, a

    ld a, [GAME_TIMER_LOWER]
    and b
    cp 0
    jr z, .done_move\@

        ld a, [(\1 + OAMA_Y)]
        inc a
        ld [(\1 + OAMA_Y)], a

        cp SCORE_DISPLAY_HEIGHT
        jr nz, .done_move\@

            ld a, \2
            ld [(\1 + OAMA_Y)], a
            ld a, \4
            ld [(\1 + OAMA_X)], a

.done_move\@
endm

macro UpdateEnemyDiagonal
    ld a, [GAME_LEVEL]
    ld b, a
    ld a, \3
    sub a, b
    ld b, a

    ld a, [GAME_TIMER_LOWER]
    and b
    cp 0
    jr z, .done_move_vertical\@

        ld a, [(\1 + OAMA_Y)]
        inc a
        ld [(\1 + OAMA_Y)], a



        cp SCORE_DISPLAY_HEIGHT
        jr nz, .done_move_vertical\@

            ld a, \2
            ld [(\1 + OAMA_Y)], a
            ld a, \4
            ld [(\1 + OAMA_X)], a

    .done_movevertical\@

    ld a, [(\1 + OAMA_X)]
    inc a
    ld [(\1 + OAMA_X)], a


endm

endc




/*
this makes both cars start at random position at the beginning but i'll prefer making one random and one fix
macro InitEnemy
    RANDOM_X
    ld [(\1 + OAMA_X)], a
    copy [(\1 + OAMA_Y)], \3
    copy [(\1 + OAMA_TILEID)], \4
    copy [(\1 + OAMA_FLAGS)], ENEMY_FLAGS
endm

macro UpdateEnemy
    ld a, [GAME_LEVEL]
    ld b, a
    ld a, \3
    sub a, b
    ld b, a

    ld a, [GAME_TIMER_LOWER]
    and b
    cp 0
    jr z, .done_move\@

        ld a, [(\1 + OAMA_Y)]
        inc a
        ld [(\1 + OAMA_Y)], a

        cp SCORE_DISPLAY_HEIGHT
        jr nz, .done_move\@

            ld a, \2
            ld [(\1 + OAMA_Y)], a
            RANDOM_X
            ld [(\1 + OAMA_X)], a

.done_move\@
endm
*/


/**
this is the original one that we did earlier on

section "enemy", rom0

init_enemy_0:
    copy [ENEMY_SPRITE_0 + OAMA_X], ENEMY_FIXED_X_0
    copy [ENEMY_SPRITE_0 + OAMA_Y], ENEMY_START_Y_0
    copy [ENEMY_SPRITE_0 + OAMA_TILEID], ENEMY_TILEID_0
    copy [ENEMY_SPRITE_0 + OAMA_FLAGS], ENEMY_FLAGS
    ret

update_enemy_0:
    ld a, [GAME_LEVEL]
    ld b, a
    ld a, 3
    sub a, b
    ld b, a

    ld a, [GAME_TIMER_LOWER]

    and b
    cp 0
    jr z, .done_move_enemy

    ld a, [ENEMY_SPRITE_0 + OAMA_Y]
    inc a
    ld [ENEMY_SPRITE_0 + OAMA_Y], a

    cp SCORE_DISPLAY_HEIGHT
    jr nz, .done_move_enemy
        ld a, ENEMY_START_Y_0
        ld [ENEMY_SPRITE_0 + OAMA_Y], a
    .done_move_enemy
    ret

init_enemy_1:
    copy [ENEMY_SPRITE_1 + OAMA_X], ENEMY_FIXED_X_1
    copy [ENEMY_SPRITE_1 + OAMA_Y], ENEMY_START_Y_1
    copy [ENEMY_SPRITE_1 + OAMA_TILEID], ENEMY_TILEID_1
    copy [ENEMY_SPRITE_1 + OAMA_FLAGS], ENEMY_FLAGS
    ret

update_enemy_1:
    ld a, [GAME_LEVEL]
    ld b, a
    ld a, 5
    sub a, b
    ld b, a

    ld a, [GAME_TIMER_LOWER]

    and b
    cp 0
    jr z, .done_move_enemy
    ld a, [ENEMY_SPRITE_1 + OAMA_Y]
    inc a
    ld [ENEMY_SPRITE_1 + OAMA_Y], a

    cp SCORE_DISPLAY_HEIGHT
    jr nz, .done_move_enemy
        ld a, ENEMY_START_Y_1
        ld [ENEMY_SPRITE_1 + OAMA_Y], a
    .done_move_enemy
    ret


export init_enemy_0, update_enemy_0, init_enemy_1, update_enemy_1
*/