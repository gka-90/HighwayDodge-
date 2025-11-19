;
; @file level_1.asm
; @author George Gordon and Gideon Kobea
; @date 11/18/2025
; @brief contains the logic for all three levels
;

include "src/utils.inc"
include "src/hardware.inc"
include "src/wram.inc"
include "src/enemies.inc"
include "src/joypad.inc"


section "level3", rom0


init_level_3:
    call init_player
    call init_timer
    InitEnemyFixed ENEMY_SPRITE_0, ENEMY_FIXED_X_0, ENEMY_START_Y_0, ENEMY_TILEID_0
    InitEnemyFixed ENEMY_SPRITE_1, ENEMY_FIXED_X_1, ENEMY_START_Y_1, ENEMY_TILEID_1
    InitEnemyFixed ENEMY_SPRITE_2, ENEMY_FIXED_X_2, ENEMY_START_Y_2, ENEMY_TILEID_2
    copy [LEVEL_INITIALIZED], LEVEL_IS_INITIALIZED

level_3:
    ld a, [GAME_STATE]
    cp a, GAME_STATE_LEVEL_3
    jr nz, .done
        ld a, [LEVEL_INITIALIZED]
        cp a, LEVEL_IS_INITIALIZED
        jr z, .level_3
            call init_level_3
        .level_3
            call update_level_3
    .done
    ret

update_level_3:
    EngineLoopSound
    call move_player
    UpdateEnemyDiagonal ENEMY_SPRITE_0, ENEMY_START_Y_0, 3, ENEMY_FIXED_X_0
    call update_graphics
ret



export init_level_3, level_3
