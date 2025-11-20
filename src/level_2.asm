;
; @file level_2.asm
; @author George Gordon and Gideon Kobea
; @date 11/18/2025
; @brief contains the logic for all three levels
;

include "src/utils.inc"
include "src/hardware.inc"
include "src/wram.inc"
include "src/enemies.inc"
include "src/joypad.inc"


section "level2", rom0


init_level_2:
    ld a, 2
    ld [GAME_LEVEL], a
    call init_player
    call init_timer
    InitEnemyFixed ENEMY_SPRITE_0, ENEMY_FIXED_X_0, ENEMY_START_Y_0, ENEMY_TILEID_0
    InitEnemyFixed ENEMY_SPRITE_1, ENEMY_FIXED_X_1, ENEMY_START_Y_1, ENEMY_TILEID_1
    InitEnemyFixed ENEMY_SPRITE_2, ENEMY_FIXED_X_2, ENEMY_START_Y_2, ENEMY_TILEID_2
    copy [LEVEL_INITIALIZED], LEVEL_IS_INITIALIZED

level_2:
    ld a, [GAME_STATE]
    cp a, GAME_STATE_LEVEL_2
    jr nz, .done
        ld a, [LEVEL_INITIALIZED]
        cp a, LEVEL_IS_INITIALIZED
        jr z, .level_2_loop
            call init_level_2
        .level_2_loop
            call update_level_2
    .done
    ret

update_level_2:
    EngineLoopSound
    call move_player
    UpdateEnemyFixed ENEMY_SPRITE_0, ENEMY_START_Y_0, 3, ENEMY_FIXED_X_0
    UpdateEnemyFixed ENEMY_SPRITE_1, ENEMY_START_Y_1, 4, ENEMY_FIXED_X_1
    UpdateEnemyFixed ENEMY_SPRITE_2, ENEMY_START_Y_2, 5, ENEMY_FIXED_X_2
    call update_graphics
ret



export init_level_2, level_2, update_level_2
