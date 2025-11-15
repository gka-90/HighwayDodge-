;
; @file endscreen.asm
; @author Goerge Gordon and Gideon Kobea
; @date 11/14/2025
; @brief initializes endscreen

include "src/utils.inc"
include "src/hardware.inc"
include "src/wram.inc"

section "endscreen", rom0

def TILES_COUNT                     equ (384)
def BYTES_PER_TILE                  equ (16)
def TILES_BYTE_SIZE                 equ (TILES_COUNT * BYTES_PER_TILE)

def TILEMAPS_COUNT                  equ (2)
def BYTES_PER_TILEMAP               equ (1024)
def TILEMAPS_BYTE_SIZE              equ (TILEMAPS_COUNT * BYTES_PER_TILEMAP)

def GRAPHICS_DATA_SIZE              equ (TILES_BYTE_SIZE + TILEMAPS_BYTE_SIZE)
def GRAPHICS_DATA_ADDRESS_END       equ ($8000)
def GRAPHICS_DATA_ADDRESS_START     equ (GRAPHICS_DATA_ADDRESS_END - GRAPHICS_DATA_SIZE)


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

init_endscreen_graphics:
    ; init the palettes
    ld a, %11100100
    ld [rBGP], a
    ld [rOBP0], a
    ld [rOBP1], a

    ; init graphics data
    InitOAM
    LoadGraphicsDataIntoVRAM

    LoadTilemap THIRD_TILEMAP, _SCRN1

    ld de, LOSE_MESSAGE
    ld hl, WINDOW_DISPLAY_START
    call write_to_window

    ; enable the vblank interrupt
    ld a, IEF_VBLANK
    ld [rIE], a
    ei

    ; place the window at the top of the LCD
    ld a, WINDOW_START_X
    ld [rWX], a
    ld a, WINDOW_START_Y
    ld [rWY], a

    ; set the background position
    ld a, BACKGROUND_START_X
    ld [rSCX], a
    ld a, BACKGROUND_START_Y
    ld [rSCY], a

    ld a, GAME_STATE_NOT_STARTED
    ld [GAME_STATE], a

    ret

export init_endscreen_graphics

