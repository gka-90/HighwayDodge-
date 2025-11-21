;
; @file level_2.asm
; @author George Gordon and Gideon Kobea
; @date 11/20/2025
; @brief contains the logic for the final level
;

include "src/utils.inc"
include "src/hardware.inc"
include "src/wram.inc"
include "src/enemies.inc"
include "src/joypad.inc"


section "finallevel", rom0

def FINAL_LEVEL_DURATION              equ (60)
def LEVEL_F_PHASE_1_ENDTIME           equ (40)
def LEVEL_F_PHASE_2_ENDTIME           equ (20)
def LEVEL_F_SPRITE_0_SPEED_1          equ (2)

def LEVEL_F_SPRITES_SPEED_2          equ  (1)
def LEVEL_F_SPRITES_SPEED_3          equ  (1)


init_level_f:
    ld a, FINAL_LEVEL_DURATION
    call init_timer
    InitEnemyFixed ENEMY_SPRITE_0, ENEMY_FIXED_X_0, ENEMY_START_Y_0, ENEMY_TILEID_0
    InitEnemyFixed ENEMY_SPRITE_1, 0, 0, ENEMY_TILEID_1
    InitEnemyFixed ENEMY_SPRITE_2, 0, 0, ENEMY_TILEID_2
    copy [LEVEL_INITIALIZED], LEVEL_IS_INITIALIZED

final_level:
    ld a, [GAME_STATE]
    cp a, GAME_STATE_FINAL_LEVEL
    jr nz, .done
        ld a, [LEVEL_INITIALIZED]
        cp a, LEVEL_IS_INITIALIZED
        jr z, .level_f_loop
            call init_level_f
        .level_f_loop
            call update_level_f
    .done
    ret

update_level_f:
    EngineLoopSound
    call move_player
    
    ld a, [TIMER_SECONDS]
    inc a
    dec a
    jr nz, .not_over
        call game_won
        jp .done
    .not_over

    cp a, LEVEL_F_PHASE_2_ENDTIME
    jp c, .phase_3


    ld a, [TIMER_SECONDS]
    cp a, LEVEL_F_PHASE_1_ENDTIME
    jr c, .phase_2

    .phase_1
        UpdateEnemyRandom ENEMY_SPRITE_0, ENEMY_START_Y_0, LEVEL_F_SPRITE_0_SPEED_1, ENEMY_FIXED_X_0
        jp .continue
    .phase_2
        UpdateEnemyDiagonal ENEMY_SPRITE_0, ENEMY_START_Y_0, LEVEL_F_SPRITES_SPEED_2, ENEMY_FIXED_X_0
        UpdateEnemyDiagonal ENEMY_SPRITE_1, ENEMY_START_Y_1, LEVEL_F_SPRITES_SPEED_2, ENEMY_FIXED_X_1
        jp .continue
    
    .phase_3
        UpdateEnemyDiagonal ENEMY_SPRITE_0, ENEMY_START_Y_0, LEVEL_F_SPRITES_SPEED_3, ENEMY_FIXED_X_0
        UpdateEnemyDiagonal ENEMY_SPRITE_1, ENEMY_START_Y_1, LEVEL_F_SPRITES_SPEED_3, ENEMY_FIXED_X_1
        UpdateEnemyDiagonal ENEMY_SPRITE_2, ENEMY_START_Y_2, LEVEL_F_SPRITES_SPEED_3, ENEMY_FIXED_X_2

    .continue
    call update_graphics
    .done
ret



export init_level_2, level_2, update_level_2
