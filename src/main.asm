; Add a file header comment to all code files except hardware.inc
include "src/hardware.inc"
include "src/graphics.inc"
include "src/joypad.inc"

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
    call init_player
    EnableLCD
    InitJoypad

    ; make your game loop here. You may modify this however you'd like
    ; however, you should only call halt once

    .pre_game_loop
        halt
        UpdateJoypad
        ;need to make update_window
        call update_window
        ; cp game_state, something that indicated the game has started and start sequence is over
        ;cp 
        jr nz, .pre_game_loop

    .game_started_loop
        halt
        UpdateJoypad
        call move_player
        jr .game_started_loop

