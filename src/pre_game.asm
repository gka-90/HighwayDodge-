;
; @file pre_game.asm
; @author Goerge Gordon and Gideon Kobea
; @date 11/20/2025
; @brief the code to initialize the game and the part of the game loop before the game starts
;

include "src/hardware.inc"
include "src/joypad.inc"
include "src/utils.inc"
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

section "pre_game", rom0
    reti

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

pre_game:
    ld a, [GAME_STATE]
    cp a, GAME_STATE_NOT_STARTED
    jr nz, .done
        call update_window
    .done
    ret

initialize_game:
    copy [WINDOW_STATE], 0
    copy [GAME_STATE], 0

    DisableLCD
    call init_graphics
    EnableLCD
    InitJoypad
    call init_timer

    copy [rNR52], AUDENA_ON
    copy [rNR50], $77
    copy [rNR51], $FF
ret

export initialize_game, pre_game, ;start_screen, 