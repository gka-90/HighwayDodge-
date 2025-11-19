include "src/utils.inc"
include "src/hardware.inc"
include "src/wram.inc"

;; CITATION: Gideon used countdown idea from world 1

SECTION "timer", ROM0

macro DrawTimer
    push af
    push bc
    push de
    push hl

    ld a, \1
    ld e, 0
    cp a, 10
    jr c, .done\@
    .less_than_10\@
        inc e
        sub a, 10
        cp a, 10
        jr nc, .less_than_10\@

    .done\@

    add a, $50
    ld [\2 + 1], a

    ld a, e
    add a, $50
    ld [\2], a

    pop hl
    pop de
    pop bc
    pop af
endm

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
