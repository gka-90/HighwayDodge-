;
; @file enemy.asm
; @author George Gordon and Gideon Kobea
; @date 11/06/2025
; @brief function to initialize an enemy sprite and a function to move the sprite downward constantly.
;

include "src/hardware.inc"
include "src/utils.inc"
include "src/wram.inc"

section "enemy", rom0

init_enemy_1:
    copy [ENEMY_SPRITE_0 + OAMA_X], ENEMY_FIXED_X_0
    copy [ENEMY_SPRITE_0 + OAMA_Y], ENEMY_START_Y_0
    copy [ENEMY_SPRITE_0 + OAMA_TILEID], ENEMY_TILEID_0
    copy [ENEMY_SPRITE_0 + OAMA_FLAGS], ENEMY_FLAGS
    ret

update_enemy_1:
    ld a, [GAME_LEVEL]
    ld b, a
    ld a, 3
    sub a, b
    ld b, a

    ld a, [GAME_TIMER_LOWER]

    and b
    cp 0
    jr z, .done_move_enemy

    ld a, [ENEMY_SPRITE_0 + OAMA_Y]
    inc a
    ld [ENEMY_SPRITE_0 + OAMA_Y], a

    cp SCORE_DISPLAY_HEIGHT
    jr nz, .done_move_enemy
        ld a, ENEMY_START_Y_0
        ld [ENEMY_SPRITE_0 + OAMA_Y], a
    .done_move_enemy
    ret

init_enemy_2:
    copy [ENEMY_SPRITE_1 + OAMA_X], ENEMY_FIXED_X_1
    copy [ENEMY_SPRITE_1 + OAMA_Y], ENEMY_START_Y_1
    copy [ENEMY_SPRITE_1 + OAMA_TILEID], ENEMY_TILEID_1
    copy [ENEMY_SPRITE_1 + OAMA_FLAGS], ENEMY_FLAGS
    ret

update_enemy_2:
    ld a, [GAME_LEVEL]
    ld b, a
    ld a, 5
    sub a, b
    ld b, a

    ld a, [GAME_TIMER_LOWER]

    and b
    cp 0
    jr z, .done_move_enemy
    ld a, [ENEMY_SPRITE_1 + OAMA_Y]
    inc a
    ld [ENEMY_SPRITE_1 + OAMA_Y], a

    cp SCORE_DISPLAY_HEIGHT
    jr nz, .done_move_enemy
        ld a, ENEMY_START_Y_1
        ld [ENEMY_SPRITE_1 + OAMA_Y], a
    .done_move_enemy
    ret



export init_enemy_1, update_enemy_1, init_enemy_2, update_enemy_2
