include "src/utils.inc"
include "src/hardware.inc"
include "src/wram.inc"
include "src/enemies.inc"
include "src/joypad.inc"


section "level1", rom0

init_level1:
    call init_player

    ; ENEMY 0 random forever
    InitEnemyRandom ENEMY_SPRITE_0, ENEMY_FIXED_X_0, ENEMY_START_Y_0, ENEMY_TILEID_0

    ; ENEMY 1 random only at start
    InitEnemyFixedRandomStart ENEMY_SPRITE_1, ENEMY_FIXED_X_1, ENEMY_START_Y_1, ENEMY_TILEID_1

    ; level state
    ld a, 1
    ld [GAME_LEVEL], a

    ret


update_level1:
    halt
    UpdateJoypad

    ld a, [GAME_STATE]
    cp GAME_STATE_OVER
    jr z, .exit_level

    call move_player
    UpdateEnemyRandom ENEMY_SPRITE_0, ENEMY_START_Y_0, 3
    UpdateEnemyFixed  ENEMY_SPRITE_1, ENEMY_START_Y_1, 5, ENEMY_FIXED_X_1

    call update_graphics

    jp update_level1

.exit_level
    ret
 export init_level1, update_level1