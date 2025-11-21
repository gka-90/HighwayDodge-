;
; @file timer.asm
; @author Gideon Kobea
; @date 11/18/2025
; @code updates the timer and inits it
;

include "src/utils.inc"
include "src/hardware.inc"
include "src/wram.inc"

;; CITATION: Gideon used countdown idea from world 1

SECTION "timer", ROM0

def FRAMES_PER_SEC equ (60)

init_timer:
    ld [TIMER_SECONDS], a
    xor a
    ld [TIMER_FRAMES], a
ret

update_timer:
    ld a, [TIMER_FRAMES]
    inc a
    ld [TIMER_FRAMES], a
    cp FRAMES_PER_SEC
    jr c, .done


        xor a
        ld [TIMER_FRAMES], a

        ld a, [TIMER_SECONDS]
        dec a
        ld [TIMER_SECONDS], a

        ld a, [TIMER_SECONDS]
        inc a

    jr nz, .done
        ;call level_complete
        copy [LEVEL_INITIALIZED], LEVEL_NOT_INITIALIZED
    .done
ret

export update_timer, init_timer