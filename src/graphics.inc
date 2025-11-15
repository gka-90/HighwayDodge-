if !def(GRAPHICS_RGBINC)
def GRAPHICS_RGBINC equ 1

include "src/utils.inc"
include "src/hardware.inc"
include "src/wram.inc"

;updates the lower + upper game timer
macro UpdateGraphicsTimer
    ld a, [GAME_TIMER_LOWER]
    inc a
    ld [GAME_TIMER_LOWER], a
    jr nc, .done\@
        ld a, [GAME_TIMER_UPPER]
        inc a
        ld [GAME_TIMER_UPPER], a
.done\@
endm


;increases score every 5 frames and handles digit rollover + level-up
macro UpdateGraphicsScore
    ld a, [GAME_TIMER_LOWER]
    and 5
    cp 0
    jr nz, .done_score\@

        ld hl, WINDOW_TIMER_START
        inc hl
        ld a, [hl]
        inc a
        cp $5A
        jr nz, .roll1\@

            ;rollover first digit
            ld [hl], $50
            dec hl
            ld a, [hl]
            inc a
            cp $5A
            jr nz, .roll2\@

                ;rollover second digit = increase level
                ld a, [GAME_LEVEL]
                inc a
                ld [GAME_LEVEL], a
                ld [hl], $50
                ld hl, WINDOW_LEVEL_START
                ld a, [hl]
                inc a
                ld [hl], a

        .roll2\@
        ld [hl], a
        jr .done_score\@

        .roll1\@
        ld [hl], a

.done_score\@
endm

;scrolls the background
macro UpdateGraphicsScroll
    ld a, [rSCY]
    inc a
    ld [rSCY], a
endm


;detects START press to begin window decrease animation
macro WindowStartAnimation
    ld a, [PAD_CURR]
    and PADF_START
    jr nz, .done\@

        ld a, [GAME_STATE]
        cp GAME_STATE_NOT_STARTED
        jr nz, .done\@

            ld a, GAME_STATE_STARTING_DOWN
            ld [GAME_STATE], a
            jr .done\@

.done\@
endm


macro WindowMoveDown
    ld a, [GAME_STATE]
    cp GAME_STATE_STARTING_DOWN
    jr nz, .skip\@

        ld a, [rWY]
        inc a
        ld [rWY], a
        cp BACKGROUND_END
        jr nz, .skip\@

            ; reached bottom → switch to moving up
            ld a, GAME_STATE_STARTING_UP
            ld [GAME_STATE], a

            DisableLCD
            LoadTilemap THIRD_TILEMAP, _SCRN1
            ld de, SCORE_DISPLAY
            ld hl, WINDOW_DISPLAY_START
            call write_to_window
            EnableLCD

.skip\@
endm


macro WindowScrollUp
    ld a, [GAME_STATE]
    cp GAME_STATE_STARTING_UP
    jr nz, .done\@

        ld a, [rWY]
        cp SCORE_DISPLAY_HEIGHT
        jr nz, .keep\@

            ;reached final height = game starts
            ld a, GAME_STATE_STARTED
            ld [GAME_STATE], a
            jr .done\@

.keep\@
        dec a
        ld [rWY], a

.done\@
endm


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
