;
; @file level_1.asm
; @author George Gordon and Gideon Kobea
; @date 11/20/2025
; @brief contains the logic for the third level
;

include "src/utils.inc"
include "src/hardware.inc"
include "src/wram.inc"
include "src/enemies.inc"
include "src/joypad.inc"


section "level3", rom0

def LEVEL_3_DURATION               equ (60)
def LEVEL_3_PHASE_1_ENDTIME        equ (30)
def LEVEL_3_PHASE_1_SPEED          equ (1)
def LEVEL_3_PHASE_2_SPEED          equ (2)

init_level_3:
    ld a, LEVEL_3_DURATION
    call init_timer
    InitEnemyFixed ENEMY_SPRITE_0, ENEMY_FIXED_X_0, ENEMY_START_Y_0, ENEMY_TILEID_0
    InitEnemyFixed ENEMY_SPRITE_1, 0, 0, ENEMY_TILEID_1
    InitEnemyFixed ENEMY_SPRITE_2, 0, 0, ENEMY_TILEID_2
    copy [LEVEL_INITIALIZED], LEVEL_IS_INITIALIZED

ret 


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
    
    ld a, [TIMER_SECONDS]
    inc a
    dec a

    jr nz, .continue
        call advance_level
    .continue
    
    cp a, LEVEL_3_PHASE_1_ENDTIME
    jr c, .speed_2

    ld b, LEVEL_3_PHASE_1_SPEED
    jr .done

    .speed_2
        ld b, LEVEL_3_PHASE_2_SPEED
        jr .done

    .done

    UpdateEnemyDiagonal ENEMY_SPRITE_0, ENEMY_START_Y_0, b, ENEMY_FIXED_X_0
    call update_graphics
ret



export init_level_3, level_3
