SPLIT_KEYBOARD = yes
WPM_ENABLE = yes
SRC += oled_tetris.c
EXTRAKEY_ENABLE = yes
# Controller uses the Atmel DFU bootloader (Elite-C style), not Pro Micro's Caterina
BOOTLOADER = atmel-dfu
