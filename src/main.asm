;
; @file enemy.asm
; @author Goerge and Gideon
; @collaborators 
; @date 10/29/2025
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
    call init_enemy
    .game_started_loop
        halt
        UpdateJoypad
        call move_player
        call update_enemy
        call update_graphics ;not yet created, needs to inc background position and 
        ;eventually update what is above current background position to what is saving in ROM
        ;to create a scrolling effect that make it look like the car is travelling upward
        jp .game_started_loop
    
    .loop
    halt
    jr .loop
