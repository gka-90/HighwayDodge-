;
; @file wram.inc
; @author Goerge Gordon and Gideon Kobea
; @date 11/20/2025
; @brief all of our wram variables
;

if !def(WRAM_INC)
def WRAM_INC equ 1

rsset _RAM

; WRAM variables for joypad
def PAD_CURR    rb 1
def PAD_PREV    rb 1
def PAD_PRSS    rb 1
def PAD_RLSE    rb 1

; WRAM variables for window


; to represent wether the game has started, is currently started, currently ending, or over
def GAME_STATE          rb 1
def WINDOW_STATE        rb 1
def GAME_TIMER_LOWER    rb 1
def GAME_TIMER_UPPER    rb 1
def GAME_SCORE          rb 1
def LEVEL_INITIALIZED   rb 1
def TIMER_FRAMES        rb 1
def TIMER_SECONDS       rb 1

; WRAM variables for sprites
def SPRITE_0            rb 1
def SPRITE_1            rb 1


def WRAM_END            rb 0

def WRAM_USAGE equ (WRAM_END - _RAM)
println "WRAM usage: {d:WRAM_USAGE} bytes"
assert WRAM_USAGE <= $2000, "Too many bytes used in WRAM"

endc
