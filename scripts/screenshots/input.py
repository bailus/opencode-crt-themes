"""Send input to the X display in $DISPLAY.

Usage: input.py expand  Click the collapsed "1 edit, 1 read" line.
       input.py menu    Press Ctrl+P to open the command menu.
"""

import ctypes
import os
import sys
import time

x11 = ctypes.CDLL("libX11.so.6")
xtst = ctypes.CDLL("libXtst.so.6")
x11.XOpenDisplay.restype = ctypes.c_void_p
display = ctypes.c_void_p(x11.XOpenDisplay(os.environ["DISPLAY"].encode()))
if not display:
    sys.exit("Cannot open the X display")
NOW = ctypes.c_ulong(0)
CONTROL, P = 0xFFE3, 0x70


def flush(delay):
    x11.XFlush(display)
    time.sleep(delay)


def move(x, y):
    xtst.XTestFakeMotionEvent(display, -1, x, y, NOW)
    flush(0.3)


def key(keysym, down):
    code = x11.XKeysymToKeycode(display, ctypes.c_ulong(keysym))
    xtst.XTestFakeKeyEvent(display, code, down, NOW)
    flush(0.1)


if sys.argv[1] == "expand":
    move(100, 105)
    for down in (1, 0):
        xtst.XTestFakeButtonEvent(display, 1, down, NOW)
        flush(0.1)
    move(890, 730)  # an empty area, so that nothing is hovered
elif sys.argv[1] == "menu":
    for event in ((CONTROL, 1), (P, 1), (P, 0), (CONTROL, 0)):
        key(*event)
else:
    sys.exit(__doc__)
