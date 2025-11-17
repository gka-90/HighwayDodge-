;
; @file enemy.asm
; @author George Gordon and Gideon Kobea
; @date 11/16/2025
; @brief it initializes and updates three enemies and
;

include "src/utils.inc"
include "src/hardware.inc"
include "src/wram.inc"
include "src/enemies.inc"
include "src/joypad.inc"

section "level1", rom0



init_level1:
    call init_player

    InitEnemyFixed ENEMY_SPRITE_0, ENEMY_FIXED_X_0, ENEMY_START_Y_0, ENEMY_TILEID_0
    InitEnemyFixed ENEMY_SPRITE_1, ENEMY_FIXED_X_1, ENEMY_START_Y_1, ENEMY_TILEID_1
    InitEnemyFixed ENEMY_SPRITE_2, ENEMY_FIXED_X_2, ENEMY_START_Y_2, ENEMY_TILEID_2

    ld a, 1
    ld [GAME_LEVEL], a

    ret


update_level1:
    halt

    UpdateJoypad
    EngineLoopSound

    ld a, [GAME_STATE]
    cp GAME_STATE_OVER
    jp z, .exit_level

    call move_player

    UpdateEnemyFixed ENEMY_SPRITE_0, ENEMY_START_Y_0, 3, ENEMY_FIXED_X_0
    UpdateEnemyFixed ENEMY_SPRITE_1, ENEMY_START_Y_1, 4, ENEMY_FIXED_X_1
    UpdateEnemyFixed ENEMY_SPRITE_2, ENEMY_START_Y_2, 5, ENEMY_FIXED_X_2

    call update_graphics
    jp update_level1

.exit_level
    ret

export init_level1, update_level1
