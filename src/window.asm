;
; @file enemy.asm
; @author Goerge Gordon and Gideon Kobea
; @date 11/06/2025
; @brief functions to initialize our sprite and update its position based on input
;

include "src/utils.inc"
include "src/wram.inc"
include "src/wram.inc"

section "window", rom0

;updates the lower + upper game timer


macro NumberToTile
    ld a, /1
    add a, DIGIT_TILE_OFFSET
    ld b, a
endm

update_window:
    call window_start_animation
    call window_move_down
    call window_scroll_up
ret


update_graphics_score:

        ld hl, WINDOW_TIMER_START
        inc hl
        ld a, [hl]
        inc a
        cp $5A
        jr nz, .roll1

            ;rollover first digit
            ld [hl], $50
            dec hl
            ld a, [hl]
            inc a
            cp $5A
            jr nz, .roll2

                ;rollover second digit = increase level

        .roll2
        ld [hl], a
        jr .done_score

        .roll1
        ld [hl], a

.done_score
ret


;detects START press to begin window decrease animation
window_start_animation:
    ld a, [PAD_CURR]
    and PADF_START
    jr nz, .done
        ld a, [WINDOW_STATE]
        cp WINDOW_PRE_START
        jr nz, .done
            copy [WINDOW_STATE], WINDOW_STARTING_DOWN
            jr .done

.done
ret


window_move_down:
    ld a, [WINDOW_STATE]
    cp WINDOW_STARTING_DOWN
    jr nz, .skip

        ld a, [rWY]
        inc a
        ld [rWY], a
        cp BACKGROUND_END
        jr nz, .skip

            ; reached bottom → switch to moving up
            copy [WINDOW_STATE], WINDOW_STARTING_UP

            DisableLCD
            LoadTilemap THIRD_TILEMAP, _SCRN1
            ld de, SCORE_DISPLAY
            ld hl, WINDOW_DISPLAY_START
            call write_to_window
            EnableLCD

    .skip
ret


window_scroll_up:
    ld a, [WINDOW_STATE]
    cp WINDOW_STARTING_UP
    jr nz, .done

        ld a, [rWY]
        cp SCORE_DISPLAY_HEIGHT
        jr nz, .keep

            ;reached final height = game starts
            copy [WINDOW_STATE], WINDOW_DISPLAYING_SCORE
            copy [GAME_STATE], GAME_STATE_LEVEL_1
            jr .done

        .keep
            dec a
            ld [rWY], a
    .done
ret

increase_level:
    ld a, [GAME_LEVEL]
    inc a
    ld [GAME_LEVEL], a

    ld a, [GAME_STATE]
    inc a
    ld [GAME_STATE], a

    ld hl, WINDOW_LEVEL_START
    ld a, [hl]
    inc a
    ld [hl], a

    copy [LEVEL_INITIALIZED], LEVEL_NOT_INITIALIZED

ret

export increase_level, update_window ;  window_scroll_up, window_move_down, window_start_animation, 