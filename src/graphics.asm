;
; @file enemy.asm
; @author George and Gideon
; @date 10/29/2025
; brief: graphics constant and functions to initialize graphics as well as to update the window
;
include "src/utils.inc"
include "src/hardware.inc"
include "src/wram.inc"

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

section "vblank_interrupt", rom0[$0040]
    reti

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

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

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

section "graphics", rom0

init_graphics:
    ; init the palettes
    ld a, %11100100
    ld [rBGP], a
    ld [rOBP0], a
    ld [rOBP1], a

    ; init graphics data
    InitOAM
    LoadGraphicsDataIntoVRAM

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

update_window:

   ;check if start button is being pressed
    ld a, [PAD_CURR]
    and PADF_START
    jr nz, .check_state_for_update

        ;if start is being pressed and game start is "not yet started", then update state to starting
        ld a, [GAME_STATE]
        cp GAME_STATE_NOT_STARTED
        jr nz, .check_state_for_update

        ; Start is pressed and game is NOT_STARTED, so set state to STARTING
        ld a, GAME_STATE_STARTING
        ld [GAME_STATE], a

    .check_state_for_update:
        ; only update if game_state is starting (meaning the window is going down to reveal the game)
        ld a, [GAME_STATE]
        cp GAME_STATE_STARTING
    jr nz, .done ;if not staring, then no window movement

    .move_down:
        ; this code runs if game_state is starting (moving down)
        ld a, [rWY]
        inc a
        ld [rWY], a

        cp BACKGROUND_END
        jr nz, .done
    ; if we are at the bottom (window is off-screen), then set game_state to started
        ld a, GAME_STATE_STARTED
        ld [GAME_STATE], a

    .done
    ret

update_graphics:

    ld [rSCY], a
    inc a
    ld [rSCY], a

export init_graphics, update_window, update_graphics

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

section "graphics_data", rom0[GRAPHICS_DATA_ADDRESS_START]
incbin "assets/tileset.chr"
incbin "assets/background.tlm"
incbin "assets/window.tlm"

