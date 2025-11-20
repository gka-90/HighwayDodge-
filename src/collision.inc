;
; @file collision.asm
; @author Goerge Gordon and Gideon Kobea
; @date 11/14/2025
; @brief detects and handles collisions
if !def(COLLISION_INC)
def COLLISION_INC equ 1


include "src/utils.inc"
include "src/hardware.inc"
include "src/wram.inc"

section "collision", rom0

macro CheckCollisions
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
        CrashSound
        call handle_collision

    .no_collision\@
    endm

/*
;shows endscreen tilemap after collision
handle_collision:
    ld a, 8
    ld [PLAYER_FLASH_TIMER], a

    DisableLCD
    call clear_sprites
    EnableLCD_NoWindow

    copy [GAME_STATE], GAME_STATE_OVER
    copy [LEVEL_INITIALIZED], LEVEL_NOT_INITIALIZED
    ret
*/

handle_collision:
    ld a, 8
    ld [PLAYER_FLASH_TIMER], a

    DisableLCD
    call clear_sprites

    ld a, [GAME_LEVEL]
    cp a, 2
    jr z, .call_level_2

    ; Default or Level 1 collision
    call init_endscreen_level1
    jr .continue

.call_level_2:
    call init_endscreen_level2

.continue:
    EnableLCD_NoWindow

    copy [GAME_STATE], GAME_STATE_OVER
    copy [LEVEL_INITIALIZED], LEVEL_NOT_INITIALIZED
    ret


; sound for collsion
macro CrashSound
    ld a, %10000000
    ld [rNR41], a
    ld a, %11100000
    ld [rNR42], a
    ld a, %00011111
    ld [rNR43], a
    ld a, %11000000
    ld [rNR44], a
endm

endc