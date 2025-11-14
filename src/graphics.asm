;
; @file graphics.asm
; @author George Gordon and Gideon Kobea
; @date 11/6/2025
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

macro check_collisions
    ;load player coordinates
    ld a, [(\1 + OAMA_X)]
    ld b, a
    ld a, [\1 + OAMA_Y]
    ld c, a

    ;load player coordinates
    ld a, [\2 + OAMA_X]
    ld d, a
    ld a, [\2 + OAMA_Y]
    ld e, a

    ; if player right < enemy left
    ld a, b
    add a, 9
    cp d
    jr c, .no_collision\@

    ; if enemy right < player left
    ld a, d
    add a, 9
    cp b
    jr c, .no_collision\@


    ; if player bottom < enemy top
    ld a, c
    add a, 16
    cp e
    jr c, .no_collision\@

    ; if enemy bottom < player top
    ld a, e
    add a, 16
    cp c
    jr c, .no_collision\@

        copy [rNR10], $4E
        copy [rNR11], $80
        copy [rNR12], $F0
        copy [rNR13], $E1
        copy [rNR14], $87
    call handle_collision

    .no_collision\@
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
    ; Check if start is pressed to begin the animation
    ld a, [PAD_CURR]
    and PADF_START
    jr nz, .check_state_for_update

        ld a, [GAME_STATE]
        cp GAME_STATE_NOT_STARTED
        jr nz, .check_state_for_update

        ld a, GAME_STATE_STARTING_DOWN
        ld [GAME_STATE], a
        jr .done

    .check_state_for_update:
        ld a, [GAME_STATE]
        ; Check if the window is currently moving down
        cp GAME_STATE_STARTING_DOWN
        jr z, .move_down

        ;check if we are in scrolling up state
        cp GAME_STATE_STARTING_UP
        jr z, .scroll_up

        ;if in any other state, do nothing
    jr .done

    .move_down:
        ;this code runs if game_state is STARTING_DOWN
        ld a, [rWY]
        inc a
        ld [rWY], a
        cp BACKGROUND_END

    jr nz, .done

        ;the window has reached the bottom
        ld a, GAME_STATE_STARTING_UP
        ld [GAME_STATE], a


        DisableLCD
        LoadTilemap THIRD_TILEMAP, _SCRN1
        ld de, SCORE_DISPLAY
        ld hl, WINDOW_DISPLAY_START
        call write_to_window
        EnableLCD

    jr .done

    .scroll_up:
        ; Load the current window position into 'a'
        ld a, [rWY]

        ; Compare it with the final target height
        cp SCORE_DISPLAY_HEIGHT

        ; If they are equal, the animation is finished.
        jr nz, .keep_scrolling
            ; This code only runs when rWY == SCORE_DISPLAY_HEIGHT
            ld a, GAME_STATE_STARTED
            ld [GAME_STATE], a
            jr .done

        .keep_scrolling:
            ; If we are still scrolling, decrement the position in 'a'
            dec a
            ; And write it back to the hardware register
            ld [rWY], a

.done:
    ret

macro IsolateTopDigit
    and $F0
    srl a
    srl a
    srl a
    srl a
endm

macro IsolateBottomDigit
    and $0F ; i have to change this as a tile
endm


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

;shows endscreen tilemap after collision
handle_collision:
    DisableLCD
    call clear_sprites
    EnableLCD_NoWindow

    ld a, GAME_STATE_OVER
    ld [GAME_STATE], a
    ret

update_graphics:
    check_collisions PLAYER_SPRITE, ENEMY_SPRITE_0
    check_collisions PLAYER_SPRITE, ENEMY_SPRITE_1

    ld a, [GAME_TIMER_LOWER]
    inc a
    ld [GAME_TIMER_LOWER], a
    jr nc, .no_timer_carry
        ld a, [GAME_TIMER_UPPER]
        inc a
        ld [GAME_TIMER_UPPER], a
    .no_timer_carry

    ld a, [GAME_TIMER_LOWER]
    ;update the score every 5 frames
    and 5
    cp 0
    jr nz, .no_score_increase
        ld hl, WINDOW_TIMER_START
        inc hl
        ld a, [hl]
        inc a
        cp a, $5A
        jr nz, .no_carry_first_digit
            ld [hl], $50
            dec hl
            ld a, [hl]
            inc a
            cp a, $5A
            jr nz, .no_carry_second_digit
                ld a, [GAME_LEVEL]
                inc a
                ld [GAME_LEVEL], a
                ld [hl], $50
                ld hl, WINDOW_LEVEL_START
                ld a, [hl]
                inc a
                ld [hl], a
            .no_carry_second_digit
            ld [hl], a
        .no_carry_first_digit
        ld [hl], a

    .no_score_increase:
        ;scroll the background
        ld a, [rSCY]
        inc a
        ld [rSCY], a
    ret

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

export init_graphics, update_window, update_graphics, init_endscreen_graphics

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
    db "scoreZPP@levelZQ@@\0"

export THIRD_TILEMAP, THIRD_TILEMAP_END,
