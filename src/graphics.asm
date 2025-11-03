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

divide_by_16:
    srl a
    srl a
    srl a
    srl a
ret

;de is the address of the destination
;hl is the tile we are writing
write_to_background:
    copy [de], a
    inc de
ret

;de is the address of the number
;a is the number
write_number_to_background:
    ld b, a
    and a, 10
    ld b, a
    call write_to_background
    sub a, b
    call divide_by_16
    call write_to_background
    and a, 100
    ld b, a
    sub a, bc
    call divide_by_16    
    call write_to_background
    ret

update_graphics:
    ld a, [GAME_TIMER]
    inc a
    ld [GAME_TIMER], a

    ld [rSCY], a
    dec a
    ld [rSCY], a
    ld a, [GAME_TIMER]
    ld de, SCORE_DISPLAY_START
    write_number_to_background

    ;eventually update what is above current background position to what is saved in ROM to 
    ;to create a scrolling effect that make it look like the car is travelling upward with a more different background
    ret

export init_graphics, update_window, update_graphics

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

section "graphics_data", rom0[GRAPHICS_DATA_ADDRESS_START]
incbin "assets/tileset.chr"
incbin "assets/background.tlm"
incbin "assets/window.tlm"

;section "more_graphics_data", rom0
;THIRD_TILEMAP:
;incbin "assets/third.tlm"

;section "text_data", rom0
;PLAYER_SPRITE:
;    db "LEVEL SCORE:\0"


