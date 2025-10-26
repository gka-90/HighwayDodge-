include "src/utils.inc"
include "src/wram.inc"


; then put in player.inc file

def PLAYER_SPRITE         equ _OAMRAM
def PLAYER_START_X        equ 83
def PLAYER_START_Y        equ 60
def PLAYER_NEUTRAL_TILEID equ 0
def OAMA_NO_FLAGS         equ 0

section "player", rom0


init_player:
    copy [PLAYER_SPRITE + OAMA_X], PLAYER_START_X
    copy [PLAYER_SPRITE + OAMA_Y], PLAYER_START_Y
    copy [PLAYER_SPRITE + OAMA_TILEID], PLAYER_NEUTRAL_TILEID
    copy [PLAYER_SPRITE + OAMA_FLAGS], OAMA_NO_FLAGS

    ret

move_player:

    ld a, [PAD_CURR]
    and PADF_LEFT | PADF_RIGHT | PADF_UP | PADF_DOWN
    cp PADF_LEFT | PADF_RIGHT | PADF_UP | PADF_DOWN
    jp nz, .done_move
    ;if none are beig pressed, move to the end


    ; Handle user holding LEFT key
    ld a, [PAD_CURR]
    bit PADB_LEFT, a
    jr nz, .done_left
        ld a, [PLAYER_SPRITE + OAMA_X]
        dec a
        ld [PLAYER_SPRITE + OAMA_X], a
    .done_left

    ; Handle user holding RIGHT key
    ld a, [PAD_CURR]
    bit PADB_RIGHT, a
    jr nz, .done_right
        ld a, [PLAYER_SPRITE + OAMA_X]
        inc a
        ld [PLAYER_SPRITE + OAMA_X], a
    .done_right

    ; Handle user holding UP key
    ld a, [PAD_CURR]
    bit PADB_UP, a
    jr nz, .done_up
        ld a, [PLAYER_SPRITE + OAMA_Y]
        dec a
        ld [PLAYER_SPRITE + OAMA_Y], a
    .done_up

    ; Handle user holding DOWN key
    ld a, [PAD_CURR]
    bit PADB_DOWN, a
    jr nz, .done_down
        ld a, [PLAYER_SPRITE + OAMA_Y]
        inc a
        ld [PLAYER_SPRITE + OAMA_Y], a
    .done_down

.done_move

    ret

export init_player, move_player
