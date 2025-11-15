;
; @file enemy.asm
; @author George Gordon and Gideon Kobea
; @date 11/06/2025
; @brief contains the constant used by our game and and the following useful macros:
;copy, DisableLCD, InitOAM, EnableLCD
;

if !def(UTILS_INC)
def UTILS_INC equ 1



;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

include "src/hardware.inc"

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;Background and Window Constants
def WINDOW_START_X                  equ 0
def WINDOW_START_Y                  equ 0
def BACKGROUND_START_X              equ 30
def BACKGROUND_START_Y              equ 0
def BACKGROUND_END                  equ 144

def WINDOW_DISPLAY_START            equ ($9C41)
def WINDOW_DISPLAY_ROW2             equ ($9C61)
def WINDOW_TIMER_START              equ ($9C46)
def WINDOW_LEVEL_START              equ ($9C50)

def SCORE_DISPLAY_HEIGHT            equ (120)

; Game State Constants
def GAME_STATE_NOT_STARTED          equ (0)
def GAME_STATE_STARTING_UP          equ (1)
def GAME_STATE_STARTING_DOWN        equ (2)
def GAME_STATE_STARTED              equ (3)
def GAME_STATE_ENDING               equ (4)
def GAME_STATE_OVER                 equ (5)

;Player Sprite Constants
def PLAYER_SPRITE                   equ _OAMRAM
def PLAYER_START_X                  equ 83
def PLAYER_START_Y                  equ 88
def PLAYER_TILEID_0                 equ 0
def OAMA_NO_FLAGS                   equ 0

;Enemy Sprite Constants
def ENEMY_SPRITE_0                  equ (_OAMRAM + 4)
def ENEMY_FIXED_X_0                 equ 83
def ENEMY_START_Y_0                 equ 0
def ENEMY_TILEID_0                  equ 2
def ENEMY_FLAGS                     equ 0

def ENEMY_SPRITE_1                  equ (_OAMRAM + 8)
def ENEMY_FIXED_X_1                 equ 59
def ENEMY_START_Y_1                 equ 0
def ENEMY_TILEID_1                  equ 1

def ENEMY_SPRITE_2                  equ (_OAMRAM + 12)
def ENEMY_FIXED_X_2                 equ 106
def ENEMY_START_Y_2                 equ 0
def ENEMY_TILEID_2                  equ 2
; car road boundaries
def PLAYER_LEFT_MIN                 equ 48
def PLAYER_RIGHT_MAX                equ 116
def PLAYER_UP_MAX                   equ 15
def PLAYER_DOWN_MAX                 equ 120




; copy \2 into \1 through (a)
; example: copy [$FF84], 10
macro copy
    ld a, \2
    ld \1, a
endm

if !def(GRAPHICS_INC)
def GRAPHICS_INC equ 1

; disable the LCD
macro DisableLCD
    ; wait for the vblank
    .wait_vblank\@
        ld a, [rLY]
        cp a, SCRN_Y
        jr nz, .wait_vblank\@

    ; turn the LCD off
    xor a
    ld [rLCDC], a
endm

; clear the OAM
macro InitOAM
    ld c, OAM_COUNT
    ld hl, _OAMRAM + OAMA_Y
    ld de, sizeof_OAM_ATTRS
    .init_oam\@
        ld [hl], 0
        add hl, de
        dec c
        jr nz, .init_oam\@
endm

macro EnableLCD
    ; set the graphics parameters and turn the LCD on
    ld a, LCDCF_ON | LCDCF_WINON | LCDCF_WIN9C00 | LCDCF_BG8800 | LCDCF_BG9800 | LCDCF_OBJ16 | LCDCF_OBJON | LCDCF_BGON
    ld [rLCDC], a

endm

; A macro to load a tile map from one location (probably ROM)
; to another (probably VRAM)
; \1 = source address
; \2 = destination address
macro LoadTilemap
    ld hl, \1
    ld de, \2
    ld bc, BYTES_PER_TILEMAP
    .copy_tileid\@
        copy [de], [hl]
        inc hl
        inc de
        dec bc
        ld a, b
        or a, c
        jr nz, .copy_tileid\@
endm

; enable LCD without showing window layer
macro EnableLCD_NoWindow
    ld a, LCDCF_ON | LCDCF_BG8800 | LCDCF_BG9800 | LCDCF_OBJ16 | LCDCF_OBJON | LCDCF_BGON
    ld [rLCDC], a
endm



endc

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

endc
