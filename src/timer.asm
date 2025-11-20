include "src/utils.inc"
include "src/hardware.inc"
include "src/wram.inc"

;; CITATION: Gideon used countdown idea from world 1

SECTION "timer", ROM0

init_timer:
    ld a, 60
    ld [TIMER_SECONDS], a
    xor a
    ld [TIMER_FRAMES], a
ret

update_timer:
    ld a, [TIMER_FRAMES]
    inc a
    ld [TIMER_FRAMES], a
    cp 60
    jr c, .done


        xor a
        ld [TIMER_FRAMES], a

        ld a, [TIMER_SECONDS]
        dec a
        ld [TIMER_SECONDS], a

        ld a, [TIMER_SECONDS]
        inc a

    jr nz, .done
        call increase_level
        copy [LEVEL_INITIALIZED], LEVEL_NOT_INITIALIZED
    .done
ret

export update_timer, init_timer