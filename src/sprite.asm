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
    copy [PLAYER_SPRITE_0 + OAMA_TILEID], PLAYER_TILEID_0
    copy [PLAYER_SPRITE_0 + OAMA_FLAGS], OAMA_NO_FLAGS
    ret

move_player:

    ;if no direction is being pressed, move to the end
    ld a, [PAD_CURR]
    and PADF_LEFT | PADF_RIGHT | PADF_UP | PADF_DOWN
    cp 0
    jp z, .done_move


    ; Handle user holding LEFT key and check if car wants to move beyond the road
    ld a, [PAD_CURR]
    bit PADB_LEFT, a
    jr nz, .check_right
        ld a, [PLAYER_SPRITE_0 + OAMA_X]
        cp PLAYER_LEFT_MIN
        jr z, .check_right
            dec a
            ld [PLAYER_SPRITE_0 + OAMA_X], a

    .check_right
    ; Handle user holding RIGHT key and check if car wants to move beyond the road
    ld a, [PAD_CURR]
    bit PADB_RIGHT, a
    jr nz, .check_up
        ld a, [PLAYER_SPRITE_0 + OAMA_X]
        cp PLAYER_RIGHT_MAX
        jr z, .check_up
        inc a
        ld [PLAYER_SPRITE_0 + OAMA_X], a

    .check_up
    ; Handle user holding UP key and check if car wants to move above the screen
    ld a, [PAD_CURR]
    bit PADB_UP, a
    jr nz, .check_down
        ld a, [PLAYER_SPRITE_0 + OAMA_Y]
        cp PLAYER_UP_MAX
        jr z, .check_down
            dec a
            ld [PLAYER_SPRITE_0 + OAMA_Y], a

    .check_down
    ; Handle user holding DOWN key and check if car wants to move below the screen
    ld a, [PAD_CURR]
    bit PADB_DOWN, a
    jr nz, .done_move
        ld a, [PLAYER_SPRITE_0 + OAMA_Y]
        cp PLAYER_DOWN_MAX
        jr z, .done_move
            inc a
            ld [PLAYER_SPRITE_0 + OAMA_Y], a
    .done_move

    ret
check_collisions:
    ;load player coordinates
    ld a, [PLAYER_SPRITE_0 + OAMA_X]
    ld b, a
    ld a, [PLAYER_SPRITE_0 + OAMA_Y]
    ld c, a

    ;load player coordinates
    ld a, [ENEMY_SPRITE_0 + OAMA_X]
    ld d, a
    ld a, [ENEMY_SPRITE_0 + OAMA_Y]
    ld e, a

    ; if player right < enemy left
    ld a, b
    add a, 9
    cp d
    jr c, .no_collision

    ; if enemy right < player left
    ld a, d
    add a, 9
    cp b
    jr c, .no_collision


    ; if player bottom < enemy top
    ld a, c
    add a, 16
    cp e
    jr c, .no_collision

    ; if enemy bottom < player top
    ld a, e
    add a, 16
    cp c
    jr c, .no_collision

    call handle_collision
    .no_collision
    ret

;shows endscreen tilemap after collision
handle_collision:
    DisableLCD
    call clear_sprites
    EnableLCD_NoWindow

    ld a, GAME_STATE_OVER
    ld [GAME_STATE], a
    ret

clear_sprites:
    ld hl, _OAMRAM
    ld b, 40
    .clear_loop
    ld [hl], 0
    inc hl
    ld [hl], 0
    inc hl
    ld [hl], 0
    inc hl
    ld [hl], 0
    inc hl
    dec b
    jr nz, .clear_loop
    ret

export init_player, move_player, check_collisions, handle_collision,
