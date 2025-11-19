if !def(GRAPHICS_RGBINC)
def GRAPHICS_RGBINC equ 1

include "src/utils.inc"
include "src/hardware.inc"
include "src/wram.inc"



macro IsolateTopDigit
    and $F0
    srl a
    srl a
    srl a
    srl a
endm

macro IsolateBottomDigit
    and $0F ; i have to change this as a tile
endm


ENDC
