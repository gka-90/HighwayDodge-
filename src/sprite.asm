;
; @file enemy.asm
; @author Goerge and Gideon
; @date 10/29/2025
; @brief functions to initialize our sprite and update its position based on input
;

include "src/utils.inc"
include "src/wram.inc"


section "player", rom0

init_player:
    copy [PLAYER_SPRITE_0 + OAMA_X], PLAYER_START_X
    copy [PLAYER_SPRITE_0 + OAMA_Y], PLAYER_START_Y_0
    copy [PLAYER_SPRITE_0 + OAMA_TILEID], PLAYER_NEUTRAL_TILEID_0
    copy [PLAYER_SPRITE_0 + OAMA_FLAGS], OAMA_NO_FLAGS

    copy [PLAYER_SPRITE_1 + OAMA_X], PLAYER_START_X
    copy [PLAYER_SPRITE_1 + OAMA_Y], PLAYER_START_Y_1
    copy [PLAYER_SPRITE_1 + OAMA_TILEID], PLAYER_NEUTRAL_TILEID_1
    copy [PLAYER_SPRITE_1 + OAMA_FLAGS], OAMA_NO_FLAGS

    ret

move_player:

    ;if no direction is being pressed, move to the end
    ld a, [PAD_CURR]
    and PADF_LEFT | PADF_RIGHT | PADF_UP | PADF_DOWN
    cp 0
    jp z, .done_move


    ; Handle user holding LEFT key
    ld a, [PAD_CURR]
    bit PADB_LEFT, a
    jr nz, .done_left
        ld a, [PLAYER_SPRITE_0 + OAMA_X]
        dec a
        ld [PLAYER_SPRITE_0 + OAMA_X], a
        ld [PLAYER_SPRITE_1 + OAMA_X], a
    .done_left

    ; Handle user holding RIGHT key
    ld a, [PAD_CURR]
    bit PADB_RIGHT, a
    jr nz, .done_right
        ld a, [PLAYER_SPRITE_0 + OAMA_X]
        inc a
        ld [PLAYER_SPRITE_0 + OAMA_X], a
        ld [PLAYER_SPRITE_1 + OAMA_X], a
    .done_right

    ; Handle user holding UP key
    ld a, [PAD_CURR]
    bit PADB_UP, a
    jr nz, .done_up
        ld a, [PLAYER_SPRITE_0 + OAMA_Y]
        dec a
        ld [PLAYER_SPRITE_0 + OAMA_Y], a
        inc a
        ld [PLAYER_SPRITE_1 + OAMA_Y], a
    .done_up

    ; Handle user holding DOWN key
    ld a, [PAD_CURR]
    bit PADB_DOWN, a
    jr nz, .done_down
        ld a, [PLAYER_SPRITE_0 + OAMA_Y]
        inc a
        ld [PLAYER_SPRITE_0 + OAMA_Y], a
        inc a
        ld [PLAYER_SPRITE_1 + OAMA_Y], a
    .done_down

    .done_move

    ret

export init_player, move_player
