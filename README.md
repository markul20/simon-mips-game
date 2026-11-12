# Simon (MIPS Assembly)

COMP 3350 final project. A Simon game for MARS: the game flashes a sequence of
colored squares, and the player repeats it with the keys w, a, s, d.

## How to run

1. Open `simon.asm` in MARS.
2. Tools > Bitmap Display: unit 1x1, display 512x256, base address 0x10010000. Connect to MIPS.
3. Tools > Keyboard and Display MMIO Simulator. Connect to MIPS.
4. Assemble, then Run.

## Roles

- Person A (Meghan Williams): main loop and game states
- Person B (Hunter Goza): display
- Person C (Marcel Kulik): sequence and timing
- Person D (Sujay Baskiyar): input and checking
- Person E (Arib Alam): score and feedback (score, game-over screen, high score, sound)

## Notes

- Square index: 0 = w, 1 = a, 2 = s, 3 = d.
- Edit only your own part of `simon.asm`.
- Run `git pull` before you start and `git push` when you finish.
