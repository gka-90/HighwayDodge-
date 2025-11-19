;
; @file graphics.asm
; @author George Gordon and Gideon Kobea
; @date 11/6/2025
; brief: graphics constant and functions to initialize graphics as well as to update the window
;
include "src/utils.inc"
include "src/hardware.inc"
include "src/wram.inc"
include "src/collision.inc"
include "src/graphics.inc"
include "src/enemies.inc"
include "src/window.asm"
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

write_to_window:
    .loop
        ld a, [de]
        cp 0
        jp z, .done
        cp "\n"
        jp nz, .continue
            ld hl, WINDOW_DISPLAY_ROW2
        .continue
        copy [hl], [de]
        inc hl
        inc de
        jr .loop
    .done
    ret

init_graphics:
    ; background palette
    ld a, %11100100
    ld [rBGP], a

    ;normal sprite palette
    ld a, %11100100
    ld [rOBP0], a

    ; inverted sprite palette
    ld a, %00011011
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

/*
write_score_to_window:
    ld hl, WINDOW_TIMER_START
    ld a, [GAME_SCORE]
    IsolateTopDigit
    add a, 20
    ld [hl], a
    inc hl

    ld a, [GAME_SCORE]
    IsolateBottomDigit
    add a, 20
    ld [hl], a
    ret
*/

;scrolls the background
update_graphics_scroll:
    ld a, [rSCY]
    inc a
    ld [rSCY], a
ret


update_graphics:

    CheckCollisions PLAYER_SPRITE, ENEMY_SPRITE_0
    CheckCollisions PLAYER_SPRITE, ENEMY_SPRITE_1
    CheckCollisions PLAYER_SPRITE, ENEMY_SPRITE_2
    
    call update_timer
    DrawTimer [TIMER_SECONDS], WINDOW_TIMER_START
    call update_graphics_scroll
ret

export init_graphics, update_window, update_graphics, init_endscreen_graphics, write_to_window

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

section "graphics_data", rom0[GRAPHICS_DATA_ADDRESS_START]
incbin "assets/tileset.chr"
incbin "assets/background.tlm"
incbin "assets/window.tlm"

SECTION "more_graphics_data", ROM0
THIRD_TILEMAP:
    incbin "assets/endscreen.tlm"
THIRD_TILEMAP_END:

section "text_data", rom0
LOSE_MESSAGE:
    db "@@press@start@to@\n@try@again@\0"
SCORE_DISPLAY:
    db "timerZP@@levelZQ@@\0"

export THIRD_TILEMAP, THIRD_TILEMAP_END, LOSE_MESSAGE
