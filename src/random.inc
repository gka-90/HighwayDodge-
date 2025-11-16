if !DEF(RANDOM_INC)
def RANDOM_INC equ 1

include "src/utils.inc"
include "src/hardware.inc"
include "src/wram.inc"


def ROAD_LANE_MASK equ $03

macro RANDOM_X
    ld a, [rDIV]
    and a, ROAD_LANE_MASK

    ; if value is 3 = treat same as lane 2
    cp 3
    jr z, .two\@

    ; if value is 2 = lane 2
    cp 2
    jr z, .two\@

    ; if value is 1 = lane 1
    cp 1
    jr z, .one\@

.one\@
    ld a,  ENEMY_FIXED_X_1
    jr .done\@

.zero\@
    ld a, ENEMY_FIXED_X_0
    jr .done\@

.two\@
    ld a, ENEMY_FIXED_X_2

.done\@
endm

endc