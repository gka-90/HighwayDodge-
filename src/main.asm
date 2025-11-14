;
; @file enemy.asm
; @author Goerge Gordon and Gideon Kobea
; @collaborators
; @date 11/06/2025
;

include "src/hardware.inc"
include "src/joypad.inc"
include "src/utils.inc"

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

section "header", rom0[$0100]
entrypoint:
    di
    jr main
    ds ($0150 - @), 0

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

section "main", rom0[$0150]
main:
    ; perform any initialization before starting the game loop
    DisableLCD
    call init_graphics
    EnableLCD
    InitJoypad

    ;init sound
    copy [rNR52], AUDENA_ON
    copy [rNR50], $77
    copy [rNR51], $FF

    ;loop for as long as the start screen hasn't moved off screen
    .pre_game_loop
        halt
        UpdateJoypad
        call update_window
        ld a, [GAME_STATE]
        cp GAME_STATE_STARTED
        jr nz, .pre_game_loop

    ;initialize sprites
    call init_player
    call init_enemy_1
    call init_enemy_2


    .game_started_loop
        halt
        UpdateJoypad
        ld a, [GAME_STATE]
        cp GAME_STATE_OVER
        jp z, .game_over_loop
            call move_player
            call update_enemy_1
            call update_enemy_2
            call update_graphics
            jp .game_started_loop


    ;press start to restart game
    .game_over_loop
    halt
    UpdateJoypad
    ld a, [PAD_CURR]
    bit PADB_START, a
    jr z, .game_over_loop
        call restart_game
        jp .pre_game_loop



; clears the lcd and restart the game
restart_game:
    DisableLCD
    call init_endscreen_graphics
    EnableLCD

    ld a, GAME_STATE_NOT_STARTED
    ld [GAME_STATE], a
    ret
