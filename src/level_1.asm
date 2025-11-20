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
;include "src/player.asm"
;include "src/timer.asm"


section "level1", rom0


init_level_1:
    ld a, 1
    ld [GAME_LEVEL], a
    call init_timer
    call init_player
    InitEnemyFixed ENEMY_SPRITE_0, ENEMY_FIXED_X_0, ENEMY_START_Y_0, ENEMY_TILEID_0
    InitEnemyFixed ENEMY_SPRITE_1, ENEMY_FIXED_X_1, ENEMY_START_Y_1, ENEMY_TILEID_1
    copy [LEVEL_INITIALIZED], LEVEL_IS_INITIALIZED

level_1:
    ld a, [GAME_STATE]
    cp a, GAME_STATE_LEVEL_1
    jr nz, .done
        ld a, [LEVEL_INITIALIZED]
        cp a, LEVEL_IS_INITIALIZED
        jr z, .level_1
            call init_level_1
        .level_1
            call update_level_1
    .done
    ret

update_level_1:
    call update_timer
    EngineLoopSound
    call move_player
    UpdateEnemyRandom ENEMY_SPRITE_1, ENEMY_START_Y_1, 4, ENEMY_FIXED_X_1
    UpdateEnemyFixed ENEMY_SPRITE_0, ENEMY_START_Y_0, 3, ENEMY_FIXED_X_0
    call update_graphics
ret


export init_level_1, level_1, update_level_1
