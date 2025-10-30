;
; @file enemy.asm
; @author Goerge and Gideon
; @date 10/28/2025
; @brief function to initialize an enemy sprite and a function to move the sprite downward constantly.
;
include "src/hardware.inc"
include "src/utils.inc"

section "enemy", rom0

init_enemy:
    copy [ENEMY_SPRITE + OAMA_X], ENEMY_FIXED_X
    copy [ENEMY_SPRITE + OAMA_Y], ENEMY_START_Y
    copy [ENEMY_SPRITE + OAMA_TILEID], ENEMY_TILEID
    copy [ENEMY_SPRITE + OAMA_FLAGS], ENEMY_FLAGS
    ret

update_enemy:
    ld a, [ENEMY_SPRITE + OAMA_Y]
    inc a
    ld [ENEMY_SPRITE + OAMA_Y], a
    
    cp 160
    jr nz, .done_move_enemy 
        ld a, ENEMY_START_Y
        ld [ENEMY_SPRITE + OAMA_Y], a
    .done_move_enemy
    ret

export init_enemy, update_enemy