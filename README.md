# Simon (MIPS Assembly)

COMP 3350 final project, Group 13. A Simon memory game written in MIPS assembly for the MARS simulator. The game flashes a sequence of colored squares, and you repeat it with the keys `w`, `a`, `s` and `d`. Each round adds one more step, and one wrong key ends the game.

<!-- After you upload the GIF, delete this line and the arrows around the next line:
![Gameplay](media/gameplay.gif)
-->

## How to play

1. Start the program. A menu shows **1**, **2** and **3**. Press a key to pick a theme: **1** = stars, **2** = cats, **3** = trees. Click inside the Keyboard window before you press a key.
2. Watch the four squares flash in order. Each square has its own sound.
3. Repeat the sequence with the keys:
   - `w` = top square
   - `a` = left square
   - `s` = bottom square
   - `d` = right square
4. If you get the whole sequence right, all four squares flash together and a new step is added. The flashes get faster as your score goes up.
5. If you press a wrong key, the game-over screen shows your final score. To play again, run the program again.

## How to set up and run

You need MARS 4.5 (`Mars4_5.jar`) and Java.

1. Start MARS: `java -jar Mars4_5.jar`
2. Open `simon.asm` with **File > Open**.
3. Open **Tools > Bitmap Display** and set:
   - Unit width in pixels: 1
   - Unit height in pixels: 1
   - Display width in pixels: 512
   - Display height in pixels: 256
   - Base address for display: 0x10010000 (static data)

   Then click **Connect to MIPS**.
4. Open **Tools > Keyboard and Display MMIO Simulator** and click **Connect to MIPS**.
5. Click **Assemble** (F3), then **Run** (F5).
6. Click in the bottom box of the Keyboard window, then press 1, 2 or 3 to choose a theme and start playing. Turn your sound on, since the game uses MARS's MIDI sound.

## Features

- Four diamond-shaped squares with dim and bright colors
- Random sequence that grows by one step each round (up to 100 steps)
- Flashes get faster as the score increases (600 ms at the start, never below 150 ms)
- A note for each square, a chime for a correct round, and a falling tune for game over
- Three background themes (stars, cats, trees) with matching square colors
- Game-over screen with the final score drawn on the display

## How the code is organized

Everything is in `simon.asm`. Each part is marked with a comment header.

| Part | Role | Main procedures |
|---|---|---|
| A | Main loop and game states | `main` (start, add step, show sequence, player input, game over) |
| B | Display | `draw_squares`, `light_square`, `dim_square`, `sq_fill` |
| C | Sequence and timing | `add_random_step`, `play_sequence`, `get_delay` |
| D | Input and checking | `read_player_key`, `check_player_input` |
| E | Score and feedback | `show_game_over`, `show_success`, `play_tone`, themes and backgrounds |

Shared data (at the top of the file): `sequence` (the list of steps, each 0 to 3), `seq_len` (how many steps), `score`, and the color tables.

Square numbers: 0 = w, 1 = a, 2 = s, 3 = d.

## Team

- Person A: Meghan Williams
- Person B: Hunter Goza
- Person C: Marcel Kulik
- Person D: Sujay Baskiyar
- Person E: Arib Alam

## Known limitations

- No restart inside the game. Run the program again to play again.
- The score is shown only on the game-over screen.
- The sequence stops growing at 100 steps.
