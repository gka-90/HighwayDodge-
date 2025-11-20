;
; @file endscreen.asm
; @author Goerge Gordon and Gideon Kobea
; @date 11/14/2025
; @brief initializes endscreen

include "src/utils.inc"
include "src/hardware.inc"
include "src/wram.inc"
;include "src/graphics.asm"

def TILES_COUNT                     equ (384)
def BYTES_PER_TILE                  equ (16)
def TILES_BYTE_SIZE                 equ (TILES_COUNT * BYTES_PER_TILE)

def TILEMAPS_COUNT                  equ (2)
def BYTES_PER_TILEMAP               equ (1024)
def TILEMAPS_BYTE_SIZE              equ (TILEMAPS_COUNT * BYTES_PER_TILEMAP)

def GRAPHICS_DATA_SIZE              equ (TILES_BYTE_SIZE + TILEMAPS_BYTE_SIZE)
def GRAPHICS_DATA_ADDRESS_END       equ ($8000)
def GRAPHICS_DATA_ADDRESS_START     equ (GRAPHICS_DATA_ADDRESS_END - GRAPHICS_DATA_SIZE)

; load the graphics data from ROM to VRAM
macro LoadGraphicsDataIntoVRAM
    ld de, GRAPHICS_DATA_ADDRESS_START
    ld hl, _VRAM8000
    .load_tile\@
        ld a, [de]
        inc de
        ld [hli], a
        ld a, d
        cp a, high(GRAPHICS_DATA_ADDRESS_END)
        jr nz, .load_tile\@
endm

section "endscreen", rom0

game_over:
    ld a, [GAME_STATE]
    cp a, GAME_STATE_OVER
    jr nz, .done
        call restart_game
    .done
ret

init_endscreen_level1:
    ; init the palettes
    ld a, %11100100
    ld [rBGP], a
    ld [rOBP0], a
    ld [rOBP1], a

    ; init graphics data
    InitOAM
    LoadGraphicsDataIntoVRAM

    LoadTilemap THIRD_TILEMAP, _SCRN1

    ld de, LOSE_MESSAGE_L1
    ld hl, WINDOW_DISPLAY_START
    call write_to_window

    ; enable the vblank interrupt
    ld a, IEF_VBLANK
    ld [rIE], a
    ei

    ; place the window at the top of the LCD
    copy [rWX], WINDOW_START_X
    copy [rWY], WINDOW_START_Y

    ; set the background position
    copy [rSCX], BACKGROUND_START_X
    copy [rSCY], BACKGROUND_START_Y

    ret

init_endscreen_level2:
    ; init the palettes
    ld a, %11100100
    ld [rBGP], a
    ld [rOBP0], a
    ld [rOBP1], a

    ; init graphics data
    InitOAM
    LoadGraphicsDataIntoVRAM

    LoadTilemap THIRD_TILEMAP, _SCRN1

    ld de, LOSE_MESSAGE_L2
    ld hl, WINDOW_DISPLAY_START
    call write_to_window

    ; enable the vblank interrupt
    ld a, IEF_VBLANK
    ld [rIE], a
    ei

    ; place the window at the top of the LCD
    copy [rWX], WINDOW_START_X
    copy [rWY], WINDOW_START_Y

    ; set the background position
    copy [rSCX], BACKGROUND_START_X
    copy [rSCY], BACKGROUND_START_Y

    ret

init_endscreen_level3:
    ; init the palettes
    ld a, %11100100
    ld [rBGP], a
    ld [rOBP0], a
    ld [rOBP1], a

    ; init graphics data
    InitOAM
    LoadGraphicsDataIntoVRAM

    LoadTilemap THIRD_TILEMAP, _SCRN1

    ld de, WIN_MESSAGE
    ld hl, WINDOW_DISPLAY_START
    call write_to_window

    ; enable the vblank interrupt
    ld a, IEF_VBLANK
    ld [rIE], a
    ei

    ; place the window at the top of the LCD
    copy [rWX], WINDOW_START_X
    copy [rWY], WINDOW_START_Y

    ; set the background position
    copy [rSCX], BACKGROUND_START_X
    copy [rSCY], BACKGROUND_START_Y

    ret

restart_game:
    DisableLCD

    ld a, [GAME_LEVEL]
    cp 2
    jr z, .level2

    call init_endscreen_level1
    jr .set_state

.level2:
    call init_endscreen_level2

.set_state:
    EnableLCD
    copy [GAME_STATE], GAME_STATE_NOT_STARTED
    copy [WINDOW_STATE], WINDOW_PRE_START
    ret

/*
restart_game:
    DisableLCD
    call init_endscreen_level3
    EnableLCD

    copy [GAME_STATE], GAME_STATE_NOT_STARTED
    copy [WINDOW_STATE], WINDOW_PRE_START
    ret
*/

export restart_game, game_over, init_endscreen_level1, init_endscreen_level2, init_endscreen_level3

section "endscreen_data", rom0
LOSE_MESSAGE_L1:
    db "@@press@start@to@\n@try@again@\0"

LOSE_MESSAGE_L2:
    db "@you@lost@\n@try@again@\0"

WIN_MESSAGE:
    db "@you@won@\n@press@start@\n@to@start@over@\0"

SCORE_DISPLAY:
    db "timeZPP@levelZQ@@\0"

export LOSE_MESSAGE_L1, LOSE_MESSAGE_L2, SCORE_DISPLAY