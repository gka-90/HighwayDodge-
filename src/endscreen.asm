;
; @file endscreen.asm
; @author Goerge Gordon and Gideon Kobea
; @date 11/20/2025
; @brief initializes endscreen

include "src/utils.inc"
include "src/hardware.inc"
include "src/wram.inc"
include "src/enemies.inc"
include "src/joypad.inc"

section "endscreen", rom0

init_endscreen:
    copy [rWX], WINDOW_START_X
    copy [rWY], WINDOW_START_Y

    ld de, LOSE_MESSAGE
    ld hl, WINDOW_DISPLAY_START
    call write_to_window

ret


game_won:

    DisableLCD
    copy [rWX], WINDOW_START_X
    copy [rWY], WINDOW_START_Y
    call clear_sprites
    ld de, WIN_MESSAGE
    ld hl, WINDOW_DISPLAY_START
    call write_to_window
    EnableLCD

    copy [GAME_STATE], GAME_STATE_OVER
    copy [LEVEL_INITIALIZED], LEVEL_NOT_INITIALIZED

ret

restart_game:
    DisableLCD
    call clear_sprites
    call init_endscreen
    EnableLCD
    copy [GAME_STATE], GAME_STATE_NOT_STARTED
    copy [WINDOW_STATE], WINDOW_PRE_START
ret

export restart_game, game_over, game_won

section "endscreen_data", rom0
LOSE_MESSAGE:
    db "@@press@start@to@\n@try@again@\0"

WIN_MESSAGE:
    db "@@@@@you@won@@@@\0"

SCORE_DISPLAY:
    db "timeZPP@levelZQ@@\0"

export LOSE_MESSAGE, WIN_MESSAGE, SCORE_DISPLAY