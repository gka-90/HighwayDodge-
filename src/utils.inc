;
; @file enemy.asm
; @author Goerge and Gideon
; @date 10/29/2025
; @brief contains the constant used by our game and and the following useful macros:
;copy, DisableLCD, InitOAM, EnableLCD
;

if !def(UTILS_INC)
def UTILS_INC equ 1



;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

include "src/hardware.inc"

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;Background and Window Constants
def WINDOW_START_X            equ 0
def WINDOW_START_Y            equ 0
def BACKGROUND_START_X        equ 30
def BACKGROUND_START_Y        equ 0
def BACKGROUND_END            equ 144

;
def SCORE_DISPLAY_START equ 20

; Game State Constants
def GAME_STATE_NOT_STARTED          equ (0)
def GAME_STATE_STARTING             equ (1)
def GAME_STATE_STARTED              equ (2)
def GAME_STATE_OVER                 equ (2)

;Player top half Sprite Constants
def PLAYER_SPRITE_0           equ _OAMRAM
def PLAYER_START_X            equ 83
def PLAYER_START_Y_0          equ 60
def PLAYER_NEUTRAL_TILEID_0   equ 1
def OAMA_NO_FLAGS             equ 0

;Player bottom half Sprite Constants
def PLAYER_SPRITE_1          equ (_OAMRAM + 4)
def PLAYER_START_Y_1         equ 61
def PLAYER_NEUTRAL_TILEID_1  equ 17


;Enemy Sprite Constants
def ENEMY_SPRITE_0           equ (_OAMRAM + 8)
def ENEMY_FIXED_X            equ 81
def ENEMY_START_Y_0          equ 0
def ENEMY_TILEID_0           equ 211
def ENEMY_FLAGS              equ 0

def ENEMY_SPRITE_1           equ (_OAMRAM + 12)
def ENEMY_START_Y_1          equ 1
def ENEMY_TILEID_1           equ 227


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
    ld a, LCDCF_ON | LCDCF_WINON | LCDCF_WIN9C00 | LCDCF_BG8800 | LCDCF_BG9800 | LCDCF_OBJ8 | LCDCF_OBJON | LCDCF_BGON
    ld [rLCDC], a

endm

endc

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

endc

