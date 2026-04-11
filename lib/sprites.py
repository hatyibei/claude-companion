#!/usr/bin/env python3
"""sprites.py — 種族ごとのASCIIアートスプライト定義"""

# 各スプライトは3行、幅12文字以内
SPRITES = {
    "duck": [
        r"   __      ",
        r">(o )___   ",
        r" ( ._> /   ",
        r"  `---'    ",
    ],
    "cat": [
        r"  /\_/\    ",
        r" ( o.o )   ",
        r"  > ^ <    ",
        r" /|   |\   ",
    ],
    "dog": [
        r"  / \__    ",
        r" (    @\___",
        r" /         ",
        r"/   (_____/",
    ],
    "owl": [
        r"  ,___,    ",
        r"  (O,O)    ",
        r"  /)  )    ",
        r"  \" \" ",
    ],
    "fox": [
        r"  /\   /\  ",
        r" ( o . o ) ",
        r"  > w <    ",
        r"  /| |\    ",
    ],
    "dragon": [
        r"   /|/|    ",
        r"  (o o)__/ ",
        r" _/  ~  \_ ",
        r" \______/  ",
    ],
    "penguin": [
        r"   _.__    ",
        r"  (o  o)   ",
        r"  /|  |\   ",
        r"  _\  /_   ",
    ],
    "turtle": [
        r"     _     ",
        r"   _/ \__  ",
        r"  /_o___/  ",
        r"   /  \    ",
    ],
    "rabbit": [
        r"  (\(\     ",
        r"  ( -.-)   ",
        r"  o_(\")(\") ",
    ],
    "octopus": [
        r"   ___     ",
        r"  (o o)    ",
        r" /|\|/|\   ",
        r"  | | |    ",
    ],
    "ghost": [
        r"  .-.      ",
        r" (o o)     ",
        r" | O |     ",
        r" ^^^^'     ",
    ],
    "robot": [
        r"  [___]    ",
        r"  |o o|    ",
        r"  |___|    ",
        r"  /| |\    ",
    ],
}

DEFAULT_SPRITE = [
    r"   ???     ",
    r"  (. .)    ",
    r"  /| |\    ",
    r"  `` ``    ",
]

# ミニスプライト（statusLine用、2行）
MINI_SPRITES = {
    "duck":    [r">(o )_ ", r" ( ._>/"],
    "cat":     [r"/\_/\  ", r"( o.o )"],
    "dog":     [r" /\__  ", r"(  @\_ "],
    "owl":     [r"(O,O)  ", r"/)  )  "],
    "fox":     [r"/\ /\  ", r"(o.o)  "],
    "dragon":  [r" /|/|  ", r"(o o)~/"],
    "penguin": [r"(o  o) ", r"/|  |\ "],
    "turtle":  [r" _/\__ ", r"/_o___/"],
    "rabbit":  [r"(\(\   ", r"( -.-)"],
    "octopus": [r"(o o)  ", r"/|\\|/|\\"],
    "ghost":   [r"(o o)  ", r"| O |  "],
    "robot":   [r"[___]  ", r"|o o|  "],
}

DEFAULT_MINI = [r"(. .)  ", r"/| |\\  "]


def get_sprite(species):
    return SPRITES.get(species, DEFAULT_SPRITE)

def get_mini_sprite(species):
    return MINI_SPRITES.get(species, DEFAULT_MINI)


if __name__ == "__main__":
    import sys
    species = sys.argv[1] if len(sys.argv) > 1 else "duck"
    mode = sys.argv[2] if len(sys.argv) > 2 else "full"

    if mode == "mini":
        for line in get_mini_sprite(species):
            print(line)
    else:
        for line in get_sprite(species):
            print(line)
