;
; @file endscreen.asm
; @author Goerge Gordon and Gideon Kobea
; @date 11/14/2025
; @brief initializes endscreen

include "src/utils.inc"
include "src/hardware.inc"
include "src/wram.inc"

section "endscreen", rom0



game_over:
    ld a, [GAME_STATE]
    cp a, GAME_STATE_OVER
    jr nz, .done
        call restart_game
    .done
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
    copy [rWX], WINDOW_START_X
    copy [rWY], WINDOW_START_Y

    ; set the background position
    copy [rSCX], BACKGROUND_START_X
    copy [rSCY], BACKGROUND_START_Y



    ret


restart_game:
    DisableLCD
    call init_endscreen_graphics
    EnableLCD

    copy [GAME_STATE], GAME_STATE_NOT_STARTED
    copy [WINDOW_STATE], WINDOW_PRE_START
    ret

export init_endscreen_graphics, restart_game 

