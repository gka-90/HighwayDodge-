;
; @file enemy.asm
; @author George and Gideon
; @date 10/29/2025
; @brief function to initialize an enemy sprite and a function to move the sprite downward constantly.
;

include "src/hardware.inc"
include "src/utils.inc"
include "src/wram.inc"

section "enemy", rom0

init_enemy:
    copy [ENEMY_SPRITE_0 + OAMA_X], ENEMY_FIXED_X
    copy [ENEMY_SPRITE_0 + OAMA_Y], ENEMY_START_Y_0
    copy [ENEMY_SPRITE_0 + OAMA_TILEID], ENEMY_TILEID_0
    copy [ENEMY_SPRITE_0 + OAMA_FLAGS], ENEMY_FLAGS
    
    copy [ENEMY_SPRITE_1 + OAMA_X], ENEMY_FIXED_X
    copy [ENEMY_SPRITE_1 + OAMA_Y], ENEMY_START_Y_1
    copy [ENEMY_SPRITE_1 + OAMA_TILEID], ENEMY_TILEID_1
    copy [ENEMY_SPRITE_1 + OAMA_FLAGS], ENEMY_FLAGS
    ret

update_enemy:
    ld a, [ENEMY_SPRITE_0 + OAMA_Y]
    inc a
    ld [ENEMY_SPRITE_0 + OAMA_Y], a
    inc a
    ld [ENEMY_SPRITE_1 + OAMA_Y], a

    cp 160
    jr nz, .done_move_enemy 
        ld a, ENEMY_START_Y_0
        ld [ENEMY_SPRITE_0 + OAMA_Y], a
        ld a, ENEMY_START_Y_1
        ld [ENEMY_SPRITE_1 + OAMA_Y], a
    .done_move_enemy
    ret

export init_enemy, update_enemy