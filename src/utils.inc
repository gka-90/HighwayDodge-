; Add a file header comment to all code files except hardware.inc
if !def(UTILS_INC)
def UTILS_INC equ 1



;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

include "src/hardware.inc"

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

; Game State Constants
def GAME_STATE_NOT_STARTED          equ (0)
def GAME_STATE_STARTING             equ (1)
def GAME_STATE_STARTED              equ (2)

;Player top half Sprite Constants
def PLAYER_SPRITE_0          equ _OAMRAM
def PLAYER_START_X          equ 83
def PLAYER_START_Y_0          equ 60
def PLAYER_NEUTRAL_TILEID_0  equ 0
def OAMA_NO_FLAGS           equ 0

;Player bottom half Sprite Constants
def PLAYER_SPRITE_1           equ (_OAMRAM + 4)
def PLAYER_START_Y_1          equ 61
def PLAYER_NEUTRAL_TILEID_1  equ 16


;Enemy Sprite Constants
def ENEMY_SPRITE            equ (_OAMRAM + 8)
def ENEMY_FIXED_X           equ 100
def ENEMY_START_Y           equ 0
def ENEMY_TILEID           equ 1
def ENEMY_FLAGS             equ 0



; copy \2 into \1 through (a)
; example: copy [$FF84], 10
macro copy
    ld a, \2
    ld \1, a
endm

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

endc

