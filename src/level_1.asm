;
; @file level_1.asm
; @author George Gordon and Gideon Kobea
; @date 11/20/2025
; @brief contains the logic for the first level
;

include "src/utils.inc"
include "src/hardware.inc"
include "src/wram.inc"
include "src/enemies.inc"
include "src/joypad.inc"
;include "src/player.asm"
;include "src/timer.asm"

def LEVEL_1_DURATION               equ (40)
def LEVEL_1_PHASE_1_ENDTIME        equ (20)
def LEVEL_1_PHASE_1_SPEED          equ (1)
def LEVEL_1_PHASE_2_SPEED          equ (2)


section "level1", rom0


init_level_1:
    ld a, LEVEL_1_DURATION
    call init_timer
    call init_player
    InitEnemyFixed ENEMY_SPRITE_0, ENEMY_FIXED_X_0, ENEMY_START_Y_0, ENEMY_TILEID_0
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

    ld a, [TIMER_SECONDS]
    inc a
    dec a
    jr nz, .continue
        call advance_level
    .continue
    
    cp a, LEVEL_1_PHASE_1_ENDTIME
    jr c, .speed_2



    .speed_1
        ld b, LEVEL_1_PHASE_1_SPEED
        jr .done

    .speed_2
        ld b, LEVEL_1_PHASE_2_SPEED
        jr .done

    .done

    UpdateEnemyRandom ENEMY_SPRITE_0, ENEMY_START_Y_0, b, ENEMY_FIXED_X_0
    call update_graphics

ret




export init_level_1, level_1, update_level_1
