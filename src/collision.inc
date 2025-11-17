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

        copy [rNR10], $4E
        copy [rNR11], $80
        copy [rNR12], $F0
        copy [rNR13], $E1
        copy [rNR14], $87

        call handle_collision

    .no_collision\@
    endm


;shows endscreen tilemap after collision
handle_collision:
    ld a, 8
    ld [PLAYER_FLASH_TIMER], a

    DisableLCD
    call clear_sprites
    EnableLCD_NoWindow

    ld a, GAME_STATE_OVER
    ld [GAME_STATE], a
    ret

endc