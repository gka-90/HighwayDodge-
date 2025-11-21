;
; @file enemy.asm
; @author Goerge Gordon and Gideon Kobea
; @collaborators
; @date 11/20/2025
;

include "src/hardware.inc"
include "src/joypad.inc"
include "src/utils.inc"
include "src/enemies.inc"
include "src/graphics.asm"
include "src/window.asm"
include "src/player.asm"
include "src/pre_game.asm"
include "src/timer.asm"
include "src/level_1.asm"
include "src/level_2.asm"
include "src/level_3.asm"
include "src/final_level.asm"
include "src/endscreen.asm"



;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

section "header", rom0[$0100]
entrypoint:
    di
    jr main
    ds ($0150 - @), 0

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

section "main", rom0[$0150]
main:
    call initialize_game
    .game_loop
        UpdateJoypad
        halt
        call pre_game
        call level_1
        call level_2
        call level_3
        call final_level
    jr .game_loop
