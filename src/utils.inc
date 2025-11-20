;
; @file enemy.asm
; @author George Gordon and Gideon Kobea
; @date 11/06/2025
; @brief contains the constant used by our game and and the following useful macros:
;copy, DisableLCD, InitOAM, EnableLCD
;

if !def(UTILS_RGBINC)
def UTILS_RGBINC equ 1

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

include "src/hardware.inc"

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;Background and Window Constants
def WINDOW_START_X                  equ 0
def WINDOW_START_Y                  equ 0
def BACKGROUND_START_X              equ 30
def BACKGROUND_START_Y              equ 0
def BACKGROUND_END                  equ 144

def LEVEL_NOT_INITIALIZED           equ 0
def LEVEL_IS_INITIALIZED            equ 1

def WINDOW_DISPLAY_START            equ ($9C41)
def WINDOW_DISPLAY_ROW2             equ ($9C61)
def WINDOW_TIMER_START              equ ($9C46)
def WINDOW_LEVEL_START              equ ($9C4F)

def SCORE_DISPLAY_HEIGHT            equ (120)

; Game State Constants
def GAME_STATE_NOT_STARTED          equ (0)
def GAME_STATE_LEVEL_1              equ (1)
def GAME_STATE_LEVEL_2              equ (2)
def GAME_STATE_LEVEL_3              equ (3)
def GAME_STATE_FINAL_LEVEL          equ (3)
def GAME_STATE_ENDING               equ (4)
def GAME_STATE_OVER                 equ (5)
def GAME_STATE_STARTING                 equ (5)

def WINDOW_PRE_START                equ (0)
def WINDOW_STARTING_UP              equ (1)
def WINDOW_STARTING_DOWN            equ (2)
def WINDOW_DISPLAYING_SCORE         equ (3)
def WINDOW_DISPLAYING_END_SCREEN    equ (4)

;Player Sprite Constants
def PLAYER_SPRITE                   equ _OAMRAM
def PLAYER_START_X                  equ 83
def PLAYER_START_Y                  equ 88
def PLAYER_TILEID_0                 equ 0
def OAMA_NO_FLAGS                   equ 0


; car road boundaries
def PLAYER_LEFT_MIN                 equ 48
def PLAYER_RIGHT_MAX                equ 116
def PLAYER_UP_MAX                   equ 15
def PLAYER_DOWN_MAX                 equ 120

def PLAYER_FLASH_TIMER              equ 1
def DIGIT_TILE_OFFSET               equ($50)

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

macro PlayerFlashEffect
    ; if timer is 0 then ensure normal palette and exit
    ld a, [PLAYER_FLASH_TIMER]
    cp 0
    jr z, .flash_done\@

    ; decrement timer
    dec a
    ld [PLAYER_FLASH_TIMER], a

    ; decide palette using lowest bit
    and %00000001
    jr nz, .flash_on\@

    .flash_off\@
    ld a, %11100100
    ld [rOBP0], a
    jr .flash_done\@

    .flash_on\@
    ld a, %00011011
    ld [rOBP0], a

.flash_done\@
endm

;sound for game background
macro EngineLoopSound
    ld a, %01000000
    ld [rNR21], a

    ld a, %01110000
    ld [rNR22], a

    ld a, $70
    ld [rNR23], a

    ld a, %11000000
    ld [rNR24], a
endm

macro DrawTimer
    push af
    push bc
    push de
    push hl

    ld a, \1
    ld e, 0
    cp a, 10
    jr c, .done\@
    .less_than_10\@
        inc e
        sub a, 10
        cp a, 10
        jr nc, .less_than_10\@

    .done\@

    add a, $50
    ld [\2 + 1], a

    ld a, e
    add a, $50
    ld [\2], a

    pop hl
    pop de
    pop bc
    pop af
endm


endc

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

endc
