# Simon (MIPS Assembly)

COMP 3350 final project, Group 13. Simon Says memory game in MIPS assembly. It works by displaying a sequence of different color squares which have to be repeated using the w, a, s and d keys. Each round the sequence gets one step longer and if you get one key wrong the game is over.

## How to play

1. Start the program. Click inside the Keyboard window first as all the keys go into that window.
2. Pick a theme. A menu will show 1, 2 and 3. Press 1 for stars, 2 for cats or 3 for trees.
3. Pick a mode. A second menu then appears with choices **1** and **2**. Press **1** for normal or **2** for hard.
4. Watch the four squares flash in sequence. Each square has its own sound.
5. Repeat the sequence with the keys:
   - `w` = top square
   - `a` = left square
   - `s` = bottom square
   - `d` = right square
6. If you get the sequence right then all four squares flash together and a new step is added. The flash rate speeds up as your score increases.
7. If you press the wrong key the game over screen will show your final score. Press Enter to return to the menu and play again.

* Hard mode: after each sequence the four colors move to different keys. You have to follow the colors you saw, not the actual positions. After the shuffle, you get the color order.

**Change theme during play:** on your turn press T to switch to the next theme. The game will just keep waiting for your key.

## How to set up and run

You need MARS 4.5 (Mars4_5.jar) and Java.

1. Start MARS: `java -jar Mars4_5.jar`
2. Open simon.asm using File > Open.
3. Open **Tools > Bitmap Display** and set:
   - Unit width in pixels: 1
   - Unit height in pixels: 1
   - Display width in pixels: 512
   - Display height in pixels: 256
   - Base address for display: 0x10010000 (static data)

   Then click 'Connect to MIPS'.
4. Open Tools > Keyboard and Display MMIO Simulator and click Connect to MIPS.
5. Click Assemble (F3), then Run (F5).
6. Click in the bottom box of the Keyboard window and then follow the menus above. It is also suggested to turn up your sound.

## Features

- Four squares that dim and bright
- Random sequence that grows by one step each round
- Flashes get faster as the score increases, never faster than 150 ms
- Normal and hard mode
- A note for each square, a sound effect for a correct round, and a noise for the game over
- Three background themes with matching square colors, and `T` to switch theme during play
- Game over screen with the final score displayed.

## How the code is organized

All coding done in simon.asm. Each section is commented.

| Part | Role | Main procedures |
|---|---|---|
| A | Main loop and game states | `main` (start, add step, show sequence, player input, game over) |
| B | Display and color shuffle | `draw_squares`, `light_square`, `dim_square`, `sq_fill`, `shuffle_colors`, `pos_of_color` |
| C | Sequence and timing | `add_random_step`, `play_sequence`, `get_delay` |
| D | Input and checking | `read_player_key`, `check_player_input` |
| E | Score, feedback, themes | `show_game_over`, `show_success`, `play_tone`, `select_theme`, `select_difficulty`, `cycle_theme`, backgrounds, `wait_for_enter` |

Shared data: sequence, seq_len, score, theme, difficulty, color_at and the color tables.

Color numbers: 0 = green, 1 = red, 2 = yellow, 3 = blue. Key positions: 0 = w, 1 = a, 2 = s, 3 = d. In normal mode each color is on its own key. pos_of_color turns a Color into the key it is currently on.

## Team

- Person A: Meghan Williams
- Person B: Hunter Goza
- Person C: Marcel Kulik
- Person D: Sujay Baskiyar
- Person E: Arib Alam

## Known limitations

- The score is only displayed on the game over screen.
- The sequence stops growing at 100.
- Keys must be typed in the Keyboard window, not the display.
- Sound requires MARS's MIDI output, so it may be silent on a PC with no sound.
