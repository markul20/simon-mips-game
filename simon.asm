# COMP 3350 Final Project - Simon
# Team: A: Meghan Williams  B: Hunter Goza  C: Marcel Kulik  D: Sujay Baskiyar  E: Arib Alam
# Display: Unit width in pixels: 1, Unit height in pixels: 1, Display width in pixels: 512, Display height in pixels: 256, Base address for display: 0x10010000

.data
imageBuffer:    .space 0x80000      # display memory, keep this first

sequence:       .space 400
seq_len:        .word 0
score:          .word 0


# sound design
tone_pitches:   .word 60, 64, 67, 72    # by color: green, red, yellow, blue

# diamond layout
# sq_x:       .word 216, 116, 216, 316                      # w, a, s, d
# sq_y:       .word 10, 88, 166, 88
sq_cx:      .word 256, 196, 256, 316      # w, a, s, d  (diamond centers)
sq_cy:      .word 68, 128, 188, 128



sq_bright:  .word 0x00FF00, 0xFF0000, 0xFFFF00, 0x004DFF
sq_dim:     .word 0x004D00, 0x4D0000, 0x4D4D00, 0x00124D

# theme palettes, order is w, a, s, d.  Theme 0 = stars, 1 = cats, 2 = trees
palette_bright: .word 0x00FF00, 0xFF0000, 0xFFFF00, 0x004DFF      # stars
                .word 0xFFF176, 0xD7A86E, 0x89CFF0, 0xA8E6CF      # cats: yellow, light brown, baby blue, mint
                .word 0xFFD54F, 0xE57373, 0xA1887F, 0xBA68C8      # trees: sun, berry, bark, flower
palette_dim:    .word 0x004D00, 0x4D0000, 0x4D4D00, 0x00124D      # stars
                .word 0xCDBE70, 0x9C7A55, 0x6FA0BF, 0x7FB59C      # cats
                .word 0xA8893A, 0x9A4C4C, 0x6B5A53, 0x7A4D85      # trees

theme:          .word 0                  # 0 = stars, 1 = cats, 2 = trees
theme_msg:      .asciiz "Press 1 for stars, 2 for cats or 3 for trees (click the keyboard window)\n"
difficulty:     .word 0                  # 0 = normal, 1 = hard (colors shuffle after each flash)
color_at:       .word 0, 1, 2, 3         # which color sits at each key position (w, a, s, d)
diff_msg:       .asciiz "Press 1 for normal or 2 for hard (click the keyboard window). Press T on your turn to change the theme.\n"



# background designs, in theme order. To add a theme, add its label here
# and add 4 bright and 4 dim colors to the palettes above.
bg_art_table:   .word draw_background_stars, draw_background_cats, draw_background_trees
bg_art_end:


# background art - stars
red_hues:    .word 0xFF4040, 0xCC1010, 0x992020
green_hues:  .word 0x40FF40, 0x10CC10, 0x208020
blue_hues:   .word 0x5080FF, 0x3060CC, 0x2040A0
yellow_hues: .word 0xFFFF40, 0xCCCC10, 0x999920



# map format: .word width, height, fill color table, outline color table,
# then one letter per pixel
# o = outline, f = body, p = pink, e = eye, n = nose, w = whisker,
# t = trunk, l = leaf highlight, . = empty

# background art - cats


# cat colors: 0 = white (original), 1 = orange, 2 = gray, 3 = blue
cat_fills:    .word 0xFFFFFF, 0xFFB060, 0xB8B8C0, 0xA8D8F0
cat_outlines: .word 0xD8C8CC, 0xC87830, 0x808088, 0x6098C0

map_cat:
        .word 28, 16, cat_fills, cat_outlines
        .ascii "......oooo........oooo......"
        .ascii ".....oppppo......oppppo....."
        .ascii "....oppppppo....oppppppo...."
        .ascii "...oppppppooooooooppppppo..."
        .ascii "..oppoffffffffffffffffoppo.."
        .ascii "..offffffffffffffffffffffo.."
        .ascii "..offffffffffffffffffffffo.."
        .ascii "..offfffeeeffffffeeefffffo.."
        .ascii "wwofffffeeeffffffeeefffffoww"
        .ascii "..offfppeeeffffffeeeppfffo.."
        .ascii "wwofffppfffffnnfffffppfffoww"
        .ascii "..offffffffffppffffffffffo.."
        .ascii "...offffffffffffffffffffo..."
        .ascii "....offffffffffffffffffo...."
        .ascii ".....offffffffffffffffo....."
        .ascii "......oooooooooooooooo......"

# cat grid: 3 columns on the left side, 3 on the right
cat_col_x:      .word 13, 54, 95, 389, 430, 471
cat_col_dy:     .word 0, 20, 0, 0, 20, 0       # middle columns shifted down half a row


# background art - trees
.align 2
tree_fills:     .word 0x4CAF50, 0x2E9E5B, 0x7CCB4F, 0x3FB59A     # green, emerald, lime, teal
tree_outlines:  .word 0x1F6B2A, 0x17613A, 0x4E8F2A, 0x23796A

map_tree:
        .word 16, 18, tree_fills, tree_outlines
        .ascii ".....oooooo....."
        .ascii "...ooffffffoo..."
        .ascii "..offlllfffffo.."
        .ascii ".offllffffffffo."
        .ascii "offllffffffffffo"
        .ascii "offlfffffffffffo"
        .ascii "offffffffffffffo"
        .ascii "offfoffffffffffo"
        .ascii "offffffffffffffo"
        .ascii "offfffffoffffffo"
        .ascii "offffffffffffffo"
        .ascii ".offffffffffffo."
        .ascii "..offffffffffo.."
        .ascii "...oooffffooo..."
        .ascii "......tttt......"
        .ascii "......tttt......"
        .ascii "......tttt......"
        .ascii ".....tttttttt..."

# tree grid: 3 columns on each side, evenly spaced (22 pixel gaps)
tree_col_x:     .word 22, 60, 98, 398, 436, 474
tree_col_dy:    .word 0, 20, 0, 0, 20, 0       # middle columns shifted down half a row

        

.text
.globl main

# ---------- Person A: main loop and game states ----------
main:
start:
        # draws selected background art on startup
        jal select_theme              # player presses 1, 2 or 3
        jal select_difficulty         # player presses 1 (normal) or 2 (hard)
        jal apply_theme_colors        # diamond colors for the starting theme
        jal draw_background_art       # background for the starting theme




	# one-time setup: draw the squares, reset seq_len and score to 0
	# next: add_step
	sw $zero, seq_len
	sw $zero, score
	jal draw_squares # call the draw procedure
	j add_step # move on to add_step
	
add_step:
	# add one random square to the sequence
	# next: show_sequence
	jal add_random_step
	j show_sequence
	
show_sequence:
	# flash every step of the sequence
	# next: player_input
	jal play_sequence
	lw $t0, difficulty
	beq $t0, $zero, show_done        # normal mode: colors stay put
	jal shuffle_colors               # hard mode: colors move to new keys
	jal apply_theme_colors
	jal draw_squares                 # show the new layout
show_done:
	j player_input
	
player_input:
	# player repeats the sequence
	# if all correct: add_step
	# if wrong: game_over
	jal check_player_input
	beq $v0, $zero, game_over

        # ----------- sound design addition -----------
	jal show_success          # all squares light up + jingle
        # ---------------------------------------------

	lw $t0, score
	addiu $t0, $t0, 1 # add 1 to score
	sw $t0, score
	j add_step
	
game_over:
	# show game over, then fall through to exit
	jal show_game_over
	jal wait_for_enter
	j start                         # back to theme select, score and sequence reset there

# ---------- Person B: display ----------

# draw_squares: draw all four squares in their dim colors
draw_squares:
        addiu $sp, $sp, -8
        sw    $ra, 4($sp)
        sw    $s0, 0($sp)
        li    $s0, 0
ds_loop:
        move  $a0, $s0
        jal   dim_square
        addiu $s0, $s0, 1
        li    $t0, 4
        blt   $s0, $t0, ds_loop
        lw    $s0, 0($sp)
        lw    $ra, 4($sp)
        addiu $sp, $sp, 8
        jr    $ra

# Draws the square in its bright color.
# light_square:
#         beq   $a0, $zero, ls_w
#         li    $t0, 1
#         beq   $a0, $t0, ls_a
#         li    $t0, 2
#         beq   $a0, $t0, ls_s
#         li    $a1, 0x004DFF           # d: bright blue
#         j     sq_fill
# ls_w:   li    $a1, 0x00FF00           # w: bright green
#         j     sq_fill
# ls_a:   li    $a1, 0xFF0000           # a: bright red
#         j     sq_fill
# ls_s:   li    $a1, 0xFFFF00           # s: bright yellow
#         j     sq_fill


# --------- Custom background theme implementation ---------
light_square:
        sll   $t0, $a0, 2
        la    $t1, sq_bright
        addu  $t1, $t1, $t0
        lw    $a1, 0($t1)
        j     sq_fill
# -----------------------------------------------------------

# Draws the square in its dim color.
# dim_square:
#         beq   $a0, $zero, dm_w
#         li    $t0, 1
#         beq   $a0, $t0, dm_a
#         li    $t0, 2
#         beq   $a0, $t0, dm_s
#         li    $a1, 0x00124D           # d: dim blue
#         j     sq_fill
# dm_w:   li    $a1, 0x004D00           # w: dim green
#         j     sq_fill
# dm_a:   li    $a1, 0x4D0000           # a: dim red
#         j     sq_fill
# dm_s:   li    $a1, 0x4D4D00           # s: dim yellow
#         j     sq_fill



# --------- Custom background theme implementation ---------
dim_square:
        sll   $t0, $a0, 2
        la    $t1, sq_dim
        addu  $t1, $t1, $t0
        lw    $a1, 0($t1)
        j     sq_fill
# -----------------------------------------------------------




# Fills that square's diamond. $a0 = square index, $a1 = color.
# Each diamond has a half-diagonal of 58 (60 minus a 2 pixel gap).
sq_fill:
        beq   $a0, $zero, sf_w
        li    $t0, 1
        beq   $a0, $t0, sf_a
        li    $t0, 2
        beq   $a0, $t0, sf_s
        li    $t1, 316                # d: center x
        li    $t2, 128                # d: center y
        j     sf_go
sf_w:   li    $t1, 256
        li    $t2, 68
        j     sf_go
sf_a:   li    $t1, 196
        li    $t2, 128
        j     sf_go
sf_s:   li    $t1, 256
        li    $t2, 188
sf_go:
        li    $t3, -58                # dy, from top point to bottom point
sf_row:
        move  $t5, $t3
        bgez  $t5, sf_abs
        subu  $t5, $zero, $t5         # |dy|
sf_abs:
        li    $t4, 58
        subu  $t4, $t4, $t5           # half width of this row
        addu  $t6, $t2, $t3           # y
        sll   $t6, $t6, 9             # y * 512
        subu  $t7, $t1, $t4           # leftmost x
        addu  $t6, $t6, $t7
        sll   $t6, $t6, 2             # * 4 bytes
        la    $t8, imageBuffer
        addu  $t6, $t6, $t8
        sll   $t7, $t4, 1
        addiu $t7, $t7, 1             # pixels in this row
sf_px:
        sw    $a1, 0($t6)
        addiu $t6, $t6, 4
        addiu $t7, $t7, -1
        bgtz  $t7, sf_px
        addiu $t3, $t3, 1
        li    $t5, 58
        ble   $t3, $t5, sf_row
        jr    $ra
        
# shuffle_colors: randomly reorders color_at (Fisher-Yates), so the four colors
# move to different keys. Call apply_theme_colors and draw_squares afterward.
# Changes $a0, $a1, $v0 and $t0-$t5.
shuffle_colors:
        la    $t5, color_at
        li    $t0, 3                    # i = 3, 2, 1
sh_loop:
        li    $v0, 42
        li    $a0, 0
        addiu $a1, $t0, 1               # random j from 0 to i
        syscall
        sll   $t1, $t0, 2
        addu  $t1, $t5, $t1             # address of color_at[i]
        sll   $t2, $a0, 2
        addu  $t2, $t5, $t2             # address of color_at[j]
        lw    $t3, 0($t1)
        lw    $t4, 0($t2)
        sw    $t4, 0($t1)               # swap them
        sw    $t3, 0($t2)
        addiu $t0, $t0, -1
        bgtz  $t0, sh_loop
        jr    $ra

# pos_of_color: $a0 = color (0-3) -> $v0 = the key position (0-3) showing it.
# Uses only $t0, $t1 and $v0.
pos_of_color:
        la    $t0, color_at
        li    $v0, 0
poc_loop:
        lw    $t1, 0($t0)
        beq   $t1, $a0, poc_done
        addiu $t0, $t0, 4
        addiu $v0, $v0, 1
        j     poc_loop
poc_done:
        jr    $ra

# ---------- Person C: sequence and timing ----------

# add_random_step: add one random square (0-3) to the end of sequence
# Uses sequence and seq_len. nothing if array is full
add_random_step:
        lw    $t0, seq_len
        li    $t3, 100
        bge   $t0, $t3, add_done

        li    $v0, 42                   # random int: $a0 = generator id, $a1 = upper bound
        li    $a0, 0
        li    $a1, 4                    # result 0-3 comes back in $a0
        syscall

        la    $t2, sequence
        sll   $t1, $t0, 2               # each word is 4 bytes
        addu  $t2, $t2, $t1
        sw    $a0, 0($t2)               # sequence[seq_len] = random number

        addiu $t0, $t0, 1
        sw    $t0, seq_len
add_done:
        jr    $ra

# get_delay: flash time in milliseconds returns in $v0
# 600 ms at score 0, 40 ms shorter per point, never below 150 ms

get_delay:
        lw    $t0, score
        li    $t1, 40
        mul   $t1, $t0, $t1
        li    $t2, 600
        subu  $v0, $t2, $t1
        li    $t3, 150
        bge   $v0, $t3, delay_done
        move  $v0, $t3
delay_done:
        jr    $ra

# play_sequence: flash every step of sequence in order
# Calls light_square and dim_square (Person B) with square index in $a0
# The index is kept in $s2 since the called procedures may change $a0
#   $s0 = i, $s1 = seq_len, $s2 = square index, $s3 = flash delay

play_sequence:
        addiu $sp, $sp, -20
        sw    $ra, 16($sp)
        sw    $s0, 12($sp)
        sw    $s1, 8($sp)
        sw    $s2, 4($sp)
        sw    $s3, 0($sp)

        lw    $s1, seq_len
        jal   get_delay
        move  $s3, $v0

        li    $v0, 32                   # sleep syscall: $a0 = milliseconds
        li    $a0, 500                  # pause before the sequence starts
        syscall

        li    $s0, 0
play_loop:
        bge   $s0, $s1, play_done

        la    $t0, sequence
        sll   $t1, $s0, 2
        addu  $t0, $t0, $t1
        lw    $s2, 0($t0)               # color for this step
        move  $a0, $s2
        jal   pos_of_color              # which key that color sits at now
        move  $s2, $v0                  # square index for this step

        move  $a0, $s2
        jal   light_square              # (B)


        # ----------- sound design addition -----------
        move  $a0, $s2
        jal   play_tone                 # sound for this square
        # ---------------------------------------------


        li    $v0, 32
        move  $a0, $s3                  # keep it lit for the flash delay
        syscall

        move  $a0, $s2
        jal   dim_square                # (B)

        li    $v0, 32
        li    $a0, 150                  # short gap between flashes
        syscall

        addiu $s0, $s0, 1
        j     play_loop

play_done:
        lw    $s3, 0($sp)
        lw    $s2, 4($sp)
        lw    $s1, 8($sp)
        lw    $s0, 12($sp)
        lw    $ra, 16($sp)
        addiu $sp, $sp, 20
        jr    $ra

# ---------- Person D: input and checking ----------


# read_player_key:
# Wait for a valid key through Keyboard and Display MMIO.
# Returns $v0: w = 0, a = 1, s = 2, d = 3.
read_player_key:
        li    $t0, 0xffff0000       # receiver control address

read_key_wait:
        lw    $t1, 0($t0)
        andi  $t1, $t1, 1          # check receiver ready bit
        beq   $t1, $zero, read_key_wait

        lw    $t2, 4($t0)          # read character
        andi  $t2, $t2, 0x00ff

        li    $t3, 119             # ASCII 'w'
        beq   $t2, $t3, key_w
        li    $t3, 97              # ASCII 'a'
        beq   $t2, $t3, key_a
        li    $t3, 115             # ASCII 's'
        beq   $t2, $t3, key_s
        li    $t3, 100             # ASCII 'd'
        beq   $t2, $t3, key_d
        li    $t3, 116             # ASCII 't'
        beq   $t2, $t3, key_t
        li    $t3, 84              # ASCII 'T'
        beq   $t2, $t3, key_t

        j     read_key_wait        # ignore other characters

key_w:
        li    $v0, 0
        jr    $ra

key_a:
        li    $v0, 1
        jr    $ra

key_s:
        li    $v0, 2
        jr    $ra

key_d:
        li    $v0, 3
        jr    $ra

key_t:
        addiu $sp, $sp, -4         # T changes the theme, then keep waiting
        sw    $ra, 0($sp)
        jal   cycle_theme
        lw    $ra, 0($sp)
        addiu $sp, $sp, 4
        j     read_player_key      # reload the receiver address and wait again


# check_player_input:
# Compare the player's keys with sequence[0..seq_len-1].
# Flash each selected square as feedback.
# Returns $v0 = 1 if all correct, or 0 on the first mistake.
check_player_input:
        addiu $sp, $sp, -24
        sw    $ra, 20($sp)
        sw    $s0, 16($sp)
        sw    $s1, 12($sp)
        sw    $s2, 8($sp)
        sw    $s3, 4($sp)

        li    $s0, 0               # current sequence position
        lw    $s1, seq_len         # number of inputs needed

        # Discard any pending key from sequence playback.
        li    $t0, 0xffff0000
        lw    $t1, 0($t0)
        andi  $t1, $t1, 1
        beq   $t1, $zero, input_loop
        lw    $t2, 4($t0)

input_loop:
        bge   $s0, $s1, input_correct

        jal   read_player_key
        move  $s2, $v0             # save selected square

        la    $t0, sequence
        sll   $t1, $s0, 2          # word offset = position * 4
        addu  $t0, $t0, $t1
        lw    $s3, 0($t0)          # expected color
        move  $a0, $s3
        jal   pos_of_color         # which key that color sits at now
        move  $s3, $v0             # expected square

        move  $a0, $s2
        jal   light_square


        # ----------- sound design addition -----------
        move  $a0, $s2
        jal   play_tone
        # ---------------------------------------------


        li    $v0, 32              # brief visual feedback
        li    $a0, 150
        syscall

        move  $a0, $s2
        jal   dim_square

        bne   $s2, $s3, input_wrong

        addiu $s0, $s0, 1
        j     input_loop

input_correct:
        li    $v0, 1
        j     input_done

input_wrong:
        li    $v0, 0

input_done:
        lw    $s3, 4($sp)
        lw    $s2, 8($sp)
        lw    $s1, 12($sp)
        lw    $s0, 16($sp)
        lw    $ra, 20($sp)
        addiu $sp, $sp, 24
        jr    $ra

# ---------- Person E: score and feedback ----------

# .data
# msg_over:       .asciiz "GAME OVER! Final score: "
# msg_nl:         .asciiz "\n"

# .text

# show_game_over: game over screen
# Flashes the whole display red 1 time, leaves it dark red with one
# white block per point scored, and prints the final score to the console.
# Uses only $t registers plus $s0 (saved), so it is safe to call from game_over.
show_game_over:
        addiu $sp, $sp, -8
        sw    $ra, 4($sp)
        sw    $s0, 0($sp)

        jal   play_game_over_sound

        li    $s0, 1                   # number of flashes

go_flash:
        li    $a1, 0xFF0000             # bright red
        jal   fill_screen
        li    $v0, 32
        li    $a0, 250
        syscall

        li    $a1, 0x000000             # black
        jal   fill_screen
        li    $v0, 32
        li    $a0, 250
        syscall

        addiu $s0, $s0, -1
        bgtz  $s0, go_flash

        li    $a1, 0x000000             # final background: black
        jal   fill_screen

# "GAME OVER" at font size 2 (each letter 16x16)
        li    $a0, 2                    # font size
        li    $a1, 0xFFFFFF             # color: white
        li    $a2, 184                  # x
        li    $a3, 60                   # y
        jal   draw_letter_g
        addiu $a2, $a2, 16              # x += font_size * 8
        jal   draw_letter_a
        addiu $a2, $a2, 16
        jal   draw_letter_m
        addiu $a2, $a2, 16
        jal   draw_letter_e
        addiu $a2, $a2, 32              # space
        jal   draw_letter_o
        addiu $a2, $a2, 16
        jal   draw_letter_v
        addiu $a2, $a2, 16
        jal   draw_letter_e
        addiu $a2, $a2, 16
        jal   draw_letter_r

        # "SCORE"
        li    $a2, 216
        li    $a3, 110
        jal   draw_letter_s
        addiu $a2, $a2, 16
        jal   draw_letter_c
        addiu $a2, $a2, 16
        jal   draw_letter_o
        addiu $a2, $a2, 16
        jal   draw_letter_r
        addiu $a2, $a2, 16
        jal   draw_letter_e


        addiu $a2, $a2, 32              # skip E's width plus a space
        li    $a1, 0xFFFF00             # yellow
        jal   draw_score_number



        # dead faces art
        li    $a0, 134                  # center x (left of the text)
        li    $a1, 68                   # center y (same height as GAME OVER)
        li    $a2, 20                   # radius
        li    $a3, 0xFFFFFF             # white
        jal   draw_dead_face
        li    $a0, 378                  # center x (right of the text)
        jal   draw_dead_face



        lw    $s0, 0($sp)
        lw    $ra, 4($sp)
        addiu $sp, $sp, 8
        jr    $ra


        lw    $s0, 0($sp)
        lw    $ra, 4($sp)
        addiu $sp, $sp, 8
        jr    $ra

        # print the final score to the console
        # li    $v0, 4
        # la    $a0, msg_over
        # syscall
        # li    $v0, 1
        # lw    $a0, score
        # syscall
        # li    $v0, 4
        # la    $a0, msg_nl
        # syscall

        # end the game
        lw    $s0, 0($sp)
        lw    $ra, 4($sp)
        addiu $sp, $sp, 8
        jr    $ra

# fill_screen: fill the entire 512x256 display with color in $a1
fill_screen:
        la    $t0, imageBuffer
        li    $t1, 131072               # 512 * 256 pixels
fs_loop:
        sw    $a1, 0($t0)
        addiu $t0, $t0, 4
        addiu $t1, $t1, -1
        bgtz  $t1, fs_loop
        jr    $ra


# fill_cells: fills a rectangle measured in grid cells
# $t0 = col, $t1 = row, $t2 = width, $t3 = height
# Uses $t4-$t8 only. Leaves $a0-$a3 and $t9 alone.
fill_cells:
        mul   $t4, $t0, $a0
        addu  $t4, $t4, $a2             # px = x + col * size
        mul   $t5, $t1, $a0
        addu  $t5, $t5, $a3             # py = y + row * size
        sll   $t5, $t5, 9               # py * 512
        addu  $t5, $t5, $t4             # + px
        sll   $t5, $t5, 2               # * 4 bytes
        la    $t6, imageBuffer
        addu  $t5, $t5, $t6             # address of top-left pixel
        mul   $t7, $t3, $a0             # pixel rows
fc_row:
        move  $t6, $t5
        mul   $t8, $t2, $a0             # pixel columns
fc_col:
        sw    $a1, 0($t6)
        addiu $t6, $t6, 4
        addiu $t8, $t8, -1
        bgtz  $t8, fc_col
        addiu $t5, $t5, 2048            # next row (512 * 4)
        addiu $t7, $t7, -1
        bgtz  $t7, fc_row
        jr    $ra





# draw_digit: draws the digit in $v1 (0-9) by jumping to its function
# $a0 = font size, $a1 = color, $a2 = x, $a3 = y
draw_digit:
        beq   $v1, $zero, draw_number_0
        li    $t0, 1
        beq   $v1, $t0, draw_number_1
        li    $t0, 2
        beq   $v1, $t0, draw_number_2
        li    $t0, 3
        beq   $v1, $t0, draw_number_3
        li    $t0, 4
        beq   $v1, $t0, draw_number_4
        li    $t0, 5
        beq   $v1, $t0, draw_number_5
        li    $t0, 6
        beq   $v1, $t0, draw_number_6
        li    $t0, 7
        beq   $v1, $t0, draw_number_7
        li    $t0, 8
        beq   $v1, $t0, draw_number_8
        j     draw_number_9

# draw_score_number: draws the current score (up to 3 digits)
# $a0 = font size, $a1 = color, $a2 = x (left edge), $a3 = y
draw_score_number:
        addiu $sp, $sp, -12
        sw    $ra, 8($sp)
        sw    $s0, 4($sp)
        sw    $s1, 0($sp)
        lw    $s1, score                # original score
        move  $s0, $s1                  # remaining value

        li    $t0, 100
        blt   $s1, $t0, sn_tens
        div   $s0, $t0
        mflo  $v1                       # hundreds digit
        mfhi  $s0
        jal   draw_digit
        sll   $t1, $a0, 3               # x += font_size * 8
        addu  $a2, $a2, $t1
sn_tens:
        li    $t0, 10
        blt   $s1, $t0, sn_ones
        div   $s0, $t0
        mflo  $v1                       # tens digit
        mfhi  $s0
        jal   draw_digit
        sll   $t1, $a0, 3
        addu  $a2, $a2, $t1
sn_ones:
        move  $v1, $s0                  # ones digit
        jal   draw_digit

        lw    $s1, 0($sp)
        lw    $s0, 4($sp)
        lw    $ra, 8($sp)
        addiu $sp, $sp, 12
        jr    $ra





# ---------- Letters (8x8 grid, scaled by $a0) ----------
# $a0 = font size, $a1 = color, $a2 = x, $a3 = y

draw_letter_g:
        move  $t9, $ra
        li $t0, 2
        li $t1, 0
        li $t2, 4
        li $t3, 1
        jal fill_cells                  # top
        li $t0, 1
        li $t1, 1
        li $t2, 1
        li $t3, 6
        jal fill_cells                  # left
        li $t0, 2
        li $t1, 7
        li $t2, 4
        li $t3, 1
        jal fill_cells                  # bottom
        li $t0, 6
        li $t1, 5
        li $t2, 1
        li $t3, 2
        jal fill_cells                  # right lower
        li $t0, 4
        li $t1, 4
        li $t2, 3
        li $t3, 1
        jal fill_cells                  # middle hook
        jr    $t9

draw_letter_a:
        move  $t9, $ra
        li $t0, 2
        li $t1, 0
        li $t2, 4
        li $t3, 1
        jal fill_cells                  # top
        li $t0, 1
        li $t1, 1
        li $t2, 1
        li $t3, 7
        jal fill_cells                  # left
        li $t0, 6
        li $t1, 1
        li $t2, 1
        li $t3, 7
        jal fill_cells                  # right
        li $t0, 2
        li $t1, 4
        li $t2, 4
        li $t3, 1
        jal fill_cells                  # middle bar
        jr    $t9

draw_letter_m:
        move  $t9, $ra
        li $t0, 1
        li $t1, 0
        li $t2, 1
        li $t3, 8
        jal fill_cells                  # left
        li $t0, 6
        li $t1, 0
        li $t2, 1
        li $t3, 8
        jal fill_cells                  # right
        li $t0, 2
        li $t1, 1
        li $t2, 1
        li $t3, 2
        jal fill_cells                  # left diagonal
        li $t0, 5
        li $t1, 1
        li $t2, 1
        li $t3, 2
        jal fill_cells                  # right diagonal
        li $t0, 3
        li $t1, 3
        li $t2, 2
        li $t3, 2
        jal fill_cells                  # center
        jr    $t9

draw_letter_e:
        move  $t9, $ra
        li $t0, 1
        li $t1, 0
        li $t2, 1
        li $t3, 8
        jal fill_cells                  # left
        li $t0, 2
        li $t1, 0
        li $t2, 5
        li $t3, 1
        jal fill_cells                  # top
        li $t0, 2
        li $t1, 3
        li $t2, 4
        li $t3, 1
        jal fill_cells                  # middle
        li $t0, 2
        li $t1, 7
        li $t2, 5
        li $t3, 1
        jal fill_cells                  # bottom
        jr    $t9

draw_letter_o:
        move  $t9, $ra
        li $t0, 2
        li $t1, 0
        li $t2, 4
        li $t3, 1
        jal fill_cells                  # top
        li $t0, 2
        li $t1, 7
        li $t2, 4
        li $t3, 1
        jal fill_cells                  # bottom
        li $t0, 1
        li $t1, 1
        li $t2, 1
        li $t3, 6
        jal fill_cells                  # left
        li $t0, 6
        li $t1, 1
        li $t2, 1
        li $t3, 6
        jal fill_cells                  # right
        jr    $t9

draw_letter_v:
        move  $t9, $ra
        li $t0, 1
        li $t1, 0
        li $t2, 1
        li $t3, 5
        jal fill_cells                  # left
        li $t0, 6
        li $t1, 0
        li $t2, 1
        li $t3, 5
        jal fill_cells                  # right
        li $t0, 2
        li $t1, 5
        li $t2, 1
        li $t3, 2
        jal fill_cells                  # left taper
        li $t0, 5
        li $t1, 5
        li $t2, 1
        li $t3, 2
        jal fill_cells                  # right taper
        li $t0, 3
        li $t1, 7
        li $t2, 2
        li $t3, 1
        jal fill_cells                  # point
        jr    $t9

draw_letter_r:
        move  $t9, $ra
        li $t0, 1
        li $t1, 0
        li $t2, 1
        li $t3, 8
        jal fill_cells                  # left
        li $t0, 2
        li $t1, 0
        li $t2, 4
        li $t3, 1
        jal fill_cells                  # top
        li $t0, 6
        li $t1, 1
        li $t2, 1
        li $t3, 2
        jal fill_cells                  # right of the loop
        li $t0, 2
        li $t1, 3
        li $t2, 4
        li $t3, 1
        jal fill_cells                  # middle
        li $t0, 5
        li $t1, 4
        li $t2, 1
        li $t3, 2
        jal fill_cells                  # leg start
        li $t0, 6
        li $t1, 6
        li $t2, 1
        li $t3, 2
        jal fill_cells                  # leg end
        jr    $t9

draw_letter_s:
        move  $t9, $ra
        li $t0, 2
        li $t1, 0
        li $t2, 5
        li $t3, 1
        jal fill_cells                  # top
        li $t0, 1
        li $t1, 1
        li $t2, 1
        li $t3, 2
        jal fill_cells                  # upper left
        li $t0, 2
        li $t1, 3
        li $t2, 4
        li $t3, 1
        jal fill_cells                  # middle
        li $t0, 6
        li $t1, 4
        li $t2, 1
        li $t3, 3
        jal fill_cells                  # lower right
        li $t0, 1
        li $t1, 7
        li $t2, 5
        li $t3, 1
        jal fill_cells                  # bottom
        jr    $t9

draw_letter_c:
        move  $t9, $ra
        li $t0, 2
        li $t1, 0
        li $t2, 4
        li $t3, 1
        jal fill_cells                  # top
        li $t0, 2
        li $t1, 7
        li $t2, 4
        li $t3, 1
        jal fill_cells                  # bottom
        li $t0, 1
        li $t1, 1
        li $t2, 1
        li $t3, 6
        jal fill_cells                  # left
        li $t0, 6
        li $t1, 1
        li $t2, 1
        li $t3, 1
        jal fill_cells                  # top tip
        li $t0, 6
        li $t1, 6
        li $t2, 1
        li $t3, 1
        jal fill_cells                  # bottom tip
        jr    $t9


# ---------- Numbers (8x8 grid, scaled by $a0) ----------
# $a0 = font size, $a1 = color, $a2 = x, $a3 = y

draw_number_0:
        move  $t9, $ra
        li $t0, 1
        li $t1, 0
        li $t2, 6
        li $t3, 1
        jal fill_cells                  # top
        li $t0, 1
        li $t1, 7
        li $t2, 6
        li $t3, 1
        jal fill_cells                  # bottom
        li $t0, 1
        li $t1, 0
        li $t2, 1
        li $t3, 8
        jal fill_cells                  # left
        li $t0, 6
        li $t1, 0
        li $t2, 1
        li $t3, 8
        jal fill_cells                  # right
        jr    $t9

draw_number_1:
        move  $t9, $ra
        li $t0, 3
        li $t1, 0
        li $t2, 2
        li $t3, 8
        jal fill_cells                  # stem
        li $t0, 2
        li $t1, 1
        li $t2, 1
        li $t3, 1
        jal fill_cells                  # flag
        li $t0, 2
        li $t1, 7
        li $t2, 4
        li $t3, 1
        jal fill_cells                  # base
        jr    $t9

draw_number_2:
        move  $t9, $ra
        li $t0, 1
        li $t1, 0
        li $t2, 6
        li $t3, 1
        jal fill_cells                  # top
        li $t0, 6
        li $t1, 0
        li $t2, 1
        li $t3, 4
        jal fill_cells                  # upper right
        li $t0, 1
        li $t1, 3
        li $t2, 6
        li $t3, 1
        jal fill_cells                  # middle
        li $t0, 1
        li $t1, 3
        li $t2, 1
        li $t3, 5
        jal fill_cells                  # lower left
        li $t0, 1
        li $t1, 7
        li $t2, 6
        li $t3, 1
        jal fill_cells                  # bottom
        jr    $t9

draw_number_3:
        move  $t9, $ra
        li $t0, 1
        li $t1, 0
        li $t2, 6
        li $t3, 1
        jal fill_cells                  # top
        li $t0, 2
        li $t1, 3
        li $t2, 5
        li $t3, 1
        jal fill_cells                  # middle
        li $t0, 1
        li $t1, 7
        li $t2, 6
        li $t3, 1
        jal fill_cells                  # bottom
        li $t0, 6
        li $t1, 0
        li $t2, 1
        li $t3, 8
        jal fill_cells                  # right
        jr    $t9

draw_number_4:
        move  $t9, $ra
        li $t0, 1
        li $t1, 0
        li $t2, 1
        li $t3, 4
        jal fill_cells                  # upper left
        li $t0, 1
        li $t1, 3
        li $t2, 6
        li $t3, 1
        jal fill_cells                  # middle
        li $t0, 6
        li $t1, 0
        li $t2, 1
        li $t3, 8
        jal fill_cells                  # right
        jr    $t9

draw_number_5:
        move  $t9, $ra
        li $t0, 1
        li $t1, 0
        li $t2, 6
        li $t3, 1
        jal fill_cells                  # top
        li $t0, 1
        li $t1, 0
        li $t2, 1
        li $t3, 4
        jal fill_cells                  # upper left
        li $t0, 1
        li $t1, 3
        li $t2, 6
        li $t3, 1
        jal fill_cells                  # middle
        li $t0, 6
        li $t1, 3
        li $t2, 1
        li $t3, 5
        jal fill_cells                  # lower right
        li $t0, 1
        li $t1, 7
        li $t2, 6
        li $t3, 1
        jal fill_cells                  # bottom
        jr    $t9

draw_number_6:
        move  $t9, $ra
        li $t0, 1
        li $t1, 0
        li $t2, 6
        li $t3, 1
        jal fill_cells                  # top
        li $t0, 1
        li $t1, 0
        li $t2, 1
        li $t3, 8
        jal fill_cells                  # left
        li $t0, 1
        li $t1, 3
        li $t2, 6
        li $t3, 1
        jal fill_cells                  # middle
        li $t0, 6
        li $t1, 3
        li $t2, 1
        li $t3, 5
        jal fill_cells                  # lower right
        li $t0, 1
        li $t1, 7
        li $t2, 6
        li $t3, 1
        jal fill_cells                  # bottom
        jr    $t9

draw_number_7:
        move  $t9, $ra
        li $t0, 1
        li $t1, 0
        li $t2, 6
        li $t3, 1
        jal fill_cells                  # top
        li $t0, 6
        li $t1, 0
        li $t2, 1
        li $t3, 8
        jal fill_cells                  # right
        jr    $t9

draw_number_8:
        move  $t9, $ra
        li $t0, 1
        li $t1, 0
        li $t2, 6
        li $t3, 1
        jal fill_cells                  # top
        li $t0, 1
        li $t1, 3
        li $t2, 6
        li $t3, 1
        jal fill_cells                  # middle
        li $t0, 1
        li $t1, 7
        li $t2, 6
        li $t3, 1
        jal fill_cells                  # bottom
        li $t0, 1
        li $t1, 0
        li $t2, 1
        li $t3, 8
        jal fill_cells                  # left
        li $t0, 6
        li $t1, 0
        li $t2, 1
        li $t3, 8
        jal fill_cells                  # right
        jr    $t9

draw_number_9:
        move  $t9, $ra
        li $t0, 1
        li $t1, 0
        li $t2, 6
        li $t3, 1
        jal fill_cells                  # top
        li $t0, 1
        li $t1, 0
        li $t2, 1
        li $t3, 4
        jal fill_cells                  # upper left
        li $t0, 1
        li $t1, 3
        li $t2, 6
        li $t3, 1
        jal fill_cells                  # middle
        li $t0, 6
        li $t1, 0
        li $t2, 1
        li $t3, 8
        jal fill_cells                  # right
        li $t0, 1
        li $t1, 7
        li $t2, 6
        li $t3, 1
        jal fill_cells                  # bottom
        jr    $t9






# ---------- Sound Design ----------
# play_tone: play the note for a square. $a0 = key position (0-3)
# The pitch belongs to the COLOR showing at that position (color_at),
# so in hard mode the sound moves with the color.
# Changes $a0-$a3 and $v0. Uses $t0, $t1.
play_tone:
        la    $t0, color_at
        sll   $t1, $a0, 2               # position * 4 bytes
        addu  $t0, $t0, $t1
        lw    $t1, 0($t0)               # color at this key position
        sll   $t1, $t1, 2               # color * 4 bytes
        la    $t0, tone_pitches
        addu  $t0, $t0, $t1
        lw    $a0, 0($t0)               # pitch for that color
        li    $a1, 400                  # duration in ms
        li    $a2, 0                    # instrument: piano
        li    $a3, 100                  # volume
        li    $v0, 31
        syscall
        jr    $ra

# play_game_over_sound: three descending notes
play_game_over_sound:
        li    $a0, 55
        li    $a1, 300
        li    $a2, 0
        li    $a3, 110
        li    $v0, 33                   # synchronous: waits for the note
        syscall
        li    $a0, 50
        li    $v0, 33
        syscall
        li    $a0, 43
        li    $a1, 700
        li    $v0, 33
        syscall
        jr    $ra


# show_success: all four squares flash together with one soft "ting"
show_success:
        addiu $sp, $sp, -4
        sw    $ra, 0($sp)

        li    $v0, 32
        li    $a0, 250                  # little delay before the flash
        syscall

        li    $a0, 1
        jal   set_all_squares           # all bright at once

        li    $a0, 84                   # a bit lower pitch = softer
        li    $a1, 250                  # longer, gentler decay
        li    $a2, 11                   # vibraphone (softer than glockenspiel)
        li    $a3, 50                   # quieter volume
        li    $v0, 31                   # doesn't wait
        syscall

        li    $v0, 32
        li    $a0, 250                  # hold lit
        syscall

        li    $a0, 0
        jal   set_all_squares           # all dim at once

        li    $v0, 32
        li    $a0, 300                  # short pause before next sequence
        syscall

        lw    $ra, 0($sp)
        addiu $sp, $sp, 4
        jr    $ra

# set_all_squares: $a0 = 1 bright, 0 dim.
# Goes down the screen one row at a time and fills that row of every
# diamond that covers it, so all four change together.
set_all_squares:
        la    $t8, sq_bright
        bne   $a0, $zero, sas_start
        la    $t8, sq_dim
sas_start:
        li    $t0, 10                 # current y (top of the highest diamond)
sas_row:
        li    $t1, 0                  # square index
sas_sq:
        sll   $t2, $t1, 2
        la    $t3, sq_cy
        addu  $t3, $t3, $t2
        lw    $t4, 0($t3)
        subu  $t4, $t0, $t4           # dy
        bgez  $t4, sas_abs
        subu  $t4, $zero, $t4         # |dy|
sas_abs:
        li    $t5, 58
        bgt   $t4, $t5, sas_next      # row doesn't touch this diamond
        subu  $t4, $t5, $t4           # half width
        la    $t3, sq_cx
        addu  $t3, $t3, $t2
        lw    $t5, 0($t3)
        subu  $t5, $t5, $t4           # leftmost x
        addu  $t6, $t8, $t2
        lw    $t6, 0($t6)             # color
        sll   $t7, $t0, 9             # y * 512
        addu  $t7, $t7, $t5
        sll   $t7, $t7, 2
        la    $t9, imageBuffer
        addu  $t7, $t7, $t9
        sll   $t9, $t4, 1
        addiu $t9, $t9, 1             # pixels in this row
sas_px:
        sw    $t6, 0($t7)
        addiu $t7, $t7, 4
        addiu $t9, $t9, -1
        bgtz  $t9, sas_px
sas_next:
        addiu $t1, $t1, 1
        li    $t2, 4
        blt   $t1, $t2, sas_sq
        addiu $t0, $t0, 1
        li    $t2, 247                # last diamond ends at y = 246
        blt   $t0, $t2, sas_row
        jr    $ra







# ---------- Background Art ----------


# select_theme: shows a "1", "2" and "3" on a black screen and waits for the key.
# Stores 0 (stars), 1 (cats) or 2 (trees) in theme.
select_theme:
        addiu $sp, $sp, -4
        sw    $ra, 0($sp)

        li    $a1, 0x000000
        jal   fill_screen
        li    $a0, 6                    # font size
        li    $a1, 0xFFFFFF
        li    $a2, 128
        li    $a3, 104
        jal   draw_number_1
        li    $a2, 232
        jal   draw_number_2
        li    $a2, 336
        jal   draw_number_3

        li    $v0, 4                    # console hint
        la    $a0, theme_msg
        syscall

        li    $t0, 0xffff0000           # discard any old key
        lw    $t1, 0($t0)
        andi  $t1, $t1, 1
        beq   $t1, $zero, th_wait
        lw    $t2, 4($t0)
th_wait:
        lw    $t1, 0($t0)
        andi  $t1, $t1, 1
        beq   $t1, $zero, th_wait
        lw    $t2, 4($t0)
        andi  $t2, $t2, 0x00ff
        li    $t3, 49                   # '1'
        beq   $t2, $t3, th_stars
        li    $t3, 50                   # '2'
        beq   $t2, $t3, th_cats
        li    $t3, 51                   # '3'
        beq   $t2, $t3, th_trees
        j     th_wait                   # ignore other keys
th_stars:
        sw    $zero, theme
        j     th_done
th_cats:
        li    $t4, 1
        sw    $t4, theme
        j     th_done
th_trees:
        li    $t4, 2
        sw    $t4, theme
th_done:
        lw    $ra, 0($sp)
        addiu $sp, $sp, 4
        jr    $ra

# select_difficulty: shows a "1" and a "2" on a black screen and waits for the key.
# Stores 0 (normal) or 1 (hard) in difficulty.
select_difficulty:
        addiu $sp, $sp, -4
        sw    $ra, 0($sp)

        li    $a1, 0x000000
        jal   fill_screen
        li    $a0, 6                    # font size
        li    $a1, 0xFFFFFF
        li    $a2, 168
        li    $a3, 104
        jal   draw_number_1
        li    $a2, 296
        jal   draw_number_2

        li    $v0, 4                    # console hint
        la    $a0, diff_msg
        syscall

        li    $t0, 0xffff0000           # discard any old key
        lw    $t1, 0($t0)
        andi  $t1, $t1, 1
        beq   $t1, $zero, df_wait
        lw    $t2, 4($t0)
df_wait:
        lw    $t1, 0($t0)
        andi  $t1, $t1, 1
        beq   $t1, $zero, df_wait
        lw    $t2, 4($t0)
        andi  $t2, $t2, 0x00ff
        li    $t3, 49                   # '1'
        beq   $t2, $t3, df_normal
        li    $t3, 50                   # '2'
        beq   $t2, $t3, df_hard
        j     df_wait                   # ignore other keys
df_normal:
        sw    $zero, difficulty
        j     df_done
df_hard:
        li    $t4, 1
        sw    $t4, difficulty
df_done:
        lw    $ra, 0($sp)
        addiu $sp, $sp, 4
        jr    $ra

# cycle_theme: moves to the next theme (stars, cats, trees, stars...) and
# redraws the background and the four squares. Called when T is pressed.
cycle_theme:
        addiu $sp, $sp, -4
        sw    $ra, 0($sp)
        lw    $t0, theme
        addiu $t0, $t0, 1
        li    $t1, 3
        blt   $t0, $t1, ct_store
        li    $t0, 0                    # wrap back to stars
ct_store:
        sw    $t0, theme
        jal   apply_theme_colors
        jal   draw_background_art
        jal   draw_squares
        lw    $ra, 0($sp)
        addiu $sp, $sp, 4
        jr    $ra

# apply_theme_colors: copies the chosen theme's colors into sq_bright and sq_dim,
# putting color_at[p] at key position p. Uses only $t registers.
apply_theme_colors:
        lw    $t0, theme
        sll   $t0, $t0, 4               # theme * 16 bytes (4 words)
        la    $t1, palette_bright
        addu  $t1, $t1, $t0             # this theme's bright colors
        la    $t3, palette_dim
        addu  $t3, $t3, $t0             # this theme's dim colors
        la    $t2, sq_bright
        la    $t4, sq_dim
        la    $t7, color_at
        li    $t5, 4
atc_loop:
        lw    $t8, 0($t7)               # color shown at this position
        sll   $t8, $t8, 2
        addu  $t9, $t1, $t8
        lw    $t6, 0($t9)
        sw    $t6, 0($t2)               # bright
        addu  $t9, $t3, $t8
        lw    $t6, 0($t9)
        sw    $t6, 0($t4)               # dim
        addiu $t7, $t7, 4
        addiu $t2, $t2, 4
        addiu $t4, $t4, 4
        addiu $t5, $t5, -1
        bgtz  $t5, atc_loop
        jr    $ra



draw_background_art:
        addiu $sp, $sp, -4
        sw    $ra, 0($sp)

        lw    $t0, theme
        sll   $t0, $t0, 2               # index * 4 bytes
        la    $t1, bg_art_table
        addu  $t1, $t1, $t0
        lw    $t1, 0($t1)               # address of the chosen procedure
        jalr  $t1

        lw    $ra, 0($sp)
        addiu $sp, $sp, 4
        jr    $ra









# map template
# draw_map: draws any map in the format above.
# $a0 = x, $a1 = y (top-left), $a2 = pixel size, $a3 = color 0-3 (body/outline),
# $v1 = address of the map
draw_map:
        addiu $sp, $sp, -36
        sw    $ra, 32($sp)
        sw    $s0, 28($sp)
        sw    $s1, 24($sp)
        sw    $s2, 20($sp)
        sw    $s3, 16($sp)
        sw    $s4, 12($sp)
        sw    $s5, 8($sp)
        sw    $s6, 4($sp)
        sw    $s7, 0($sp)
        move  $s0, $a0                  # x
        move  $s1, $a1                  # y
        move  $s2, $a2                  # pixel size
        move  $s7, $v1                  # map address
        sll   $t0, $a3, 2
        lw    $t1, 8($s7)               # fill table from the map header
        addu  $t1, $t1, $t0
        lw    $s3, 0($t1)               # body color
        lw    $t1, 12($s7)              # outline table from the map header
        addu  $t1, $t1, $t0
        lw    $s4, 0($t1)               # outline color
        li    $s5, 0                    # row
mp_row:
        li    $s6, 0                    # column
mp_col:
        lw    $t0, 0($s7)               # map width
        mul   $t0, $s5, $t0
        addu  $t0, $t0, $s6
        addu  $t0, $t0, $s7
        lbu   $t0, 16($t0)              # letter at (col, row)
        li    $t1, 46                   # '.'
        beq   $t0, $t1, mp_next

        li    $t1, 111                  # 'o'
        move  $t2, $s4
        beq   $t0, $t1, mp_paint
        li    $t1, 102                  # 'f'
        move  $t2, $s3
        beq   $t0, $t1, mp_paint
        li    $t1, 112                  # 'p'
        li    $t2, 0xFFA0C8
        beq   $t0, $t1, mp_paint
        li    $t1, 101                  # 'e'
        li    $t2, 0x4A3A42
        beq   $t0, $t1, mp_paint
        li    $t1, 110                  # 'n'
        li    $t2, 0x9A8090
        beq   $t0, $t1, mp_paint
        li    $t1, 116                  # 't' trunk
        li    $t2, 0x8B5A2B
        beq   $t0, $t1, mp_paint
        li    $t1, 108                  # 'l' leaf highlight
        li    $t2, 0xB5F0A0
        beq   $t0, $t1, mp_paint
        li    $t2, 0x8A7A8A             # 'w'
mp_paint:
        mul   $t3, $s6, $s2
        addu  $t3, $t3, $s0             # px = x + col * size
        mul   $t4, $s5, $s2
        addu  $t4, $t4, $s1             # py = y + row * size
        sll   $t4, $t4, 9
        addu  $t4, $t4, $t3
        sll   $t4, $t4, 2
        la    $t5, imageBuffer
        addu  $t4, $t4, $t5
        move  $t6, $s2
mp_brow:
        move  $t7, $t4
        move  $t8, $s2
mp_bcol:
        sw    $t2, 0($t7)
        addiu $t7, $t7, 4
        addiu $t8, $t8, -1
        bgtz  $t8, mp_bcol
        addiu $t4, $t4, 2048
        addiu $t6, $t6, -1
        bgtz  $t6, mp_brow
mp_next:
        addiu $s6, $s6, 1
        lw    $t0, 0($s7)
        blt   $s6, $t0, mp_col          # next column
        addiu $s5, $s5, 1
        lw    $t0, 4($s7)
        blt   $s5, $t0, mp_row          # next row

        lw    $s7, 0($sp)
        lw    $s6, 4($sp)
        lw    $s5, 8($sp)
        lw    $s4, 12($sp)
        lw    $s3, 16($sp)
        lw    $s2, 20($sp)
        lw    $s1, 24($sp)
        lw    $s0, 28($sp)
        lw    $ra, 32($sp)
        addiu $sp, $sp, 36
        jr    $ra










# ---------- Stars background art ----------
# draw_background_stars: plots 24 stars of each color
draw_background_stars:
        addiu $sp, $sp, -8
        sw    $ra, 4($sp)
        sw    $s0, 0($sp)

        li    $a1, 0x000000             # black background
        jal   fill_screen

        li    $s0, 24                   # stars per color

bgs_loop:
        jal   draw_red_star
        jal   draw_green_star
        jal   draw_blue_star
        jal   draw_yellow_star
        addiu $s0, $s0, -1
        bgtz  $s0, bgs_loop
        lw    $s0, 0($sp)
        lw    $ra, 4($sp)
        addiu $sp, $sp, 8
        jr    $ra

# draw_red_star: one random red star left of the red (a) diamond
draw_red_star:
        addiu $sp, $sp, -4
        sw    $ra, 0($sp)
        li    $a0, 10                   # x from 10
        li    $a1, 100                  # ... across 100 pixels
        li    $a2, 20                   # y from 20
        li    $a3, 216                  # ... across 216 pixels
        la    $v1, red_hues
        jal   random_star
        lw    $ra, 0($sp)
        addiu $sp, $sp, 4
        jr    $ra


# draw_blue_star: one random blue star right of the blue (d) diamond
draw_blue_star:
        addiu $sp, $sp, -4
        sw    $ra, 0($sp)
        li    $a0, 392
        li    $a1, 100
        li    $a2, 20
        li    $a3, 216
        la    $v1, blue_hues
        jal   random_star
        lw    $ra, 0($sp)
        addiu $sp, $sp, 4
        jr    $ra

# draw_green_star: one random green star in the top corners beside the
# green (w) diamond. Randomly picks the left or right side.
draw_green_star:
        addiu $sp, $sp, -4
        sw    $ra, 0($sp)
        li    $v0, 42
        li    $a0, 0
        li    $a1, 2
        syscall                         # $a0 = 0 or 1
        li    $t0, 112                  # left side: x from 112
        li    $t1, 78                   # ... across 78 pixels
        beq   $a0, $zero, gs_go
        li    $t0, 322                  # right side: x from 322
        li    $t1, 66                   # ... across 66 pixels
gs_go:
        move  $a0, $t0
        move  $a1, $t1
        li    $a2, 8                    # y from 8
        li    $a3, 54                   # ... across 54 pixels
        la    $v1, green_hues
        jal   random_star
        lw    $ra, 0($sp)
        addiu $sp, $sp, 4
        jr    $ra


# draw_yellow_star: one random yellow star in the bottom corners beside the
# yellow (s) diamond. Randomly picks the left or right side.
draw_yellow_star:
        addiu $sp, $sp, -4
        sw    $ra, 0($sp)
        li    $v0, 42
        li    $a0, 0
        li    $a1, 2
        syscall                         # $a0 = 0 or 1
        li    $t0, 112                  # left side: x from 112
        li    $t1, 78                   # ... across 78 pixels
        beq   $a0, $zero, ys_go
        li    $t0, 322                  # right side: x from 322
        li    $t1, 66                   # ... across 66 pixels
ys_go:
        move  $a0, $t0
        move  $a1, $t1
        li    $a2, 192                  # y from 192
        li    $a3, 52                   # ... across 52 pixels
        la    $v1, yellow_hues
        jal   random_star
        lw    $ra, 0($sp)
        addiu $sp, $sp, 4
        jr    $ra


# random_star: draws one star at a random spot with a random size and hue
# $a0 = min x, $a1 = x range, $a2 = min y, $a3 = y range, $v1 = hue table
random_star:
        addiu $sp, $sp, -24
        sw    $ra, 20($sp)
        sw    $s0, 16($sp)
        sw    $s1, 12($sp)
        sw    $s2, 8($sp)
        sw    $s3, 4($sp)
        sw    $s4, 0($sp)
        move  $s4, $v1                  # hue table
        move  $s2, $a2                  # min y
        move  $s3, $a3                  # y range

        jal   rand_range                # x (args already in $a0, $a1)
        move  $s0, $v0
        move  $a0, $s2
        move  $a1, $s3
        jal   rand_range                # y
        move  $s1, $v0
        li    $a0, 2
        li    $a1, 4
        jal   rand_range                # arm length 2-5
        move  $a2, $v0
        move  $a0, $s4
        jal   pick_hue
        move  $a3, $v0                  # color
        move  $a0, $s0
        move  $a1, $s1
        jal   draw_star

        lw    $s4, 0($sp)
        lw    $s3, 4($sp)
        lw    $s2, 8($sp)
        lw    $s1, 12($sp)
        lw    $s0, 16($sp)
        lw    $ra, 20($sp)
        addiu $sp, $sp, 24
        jr    $ra

# rand_range: $a0 = minimum, $a1 = how many values -> $v0 = min + (0 to count-1)
# Changes $a0, $a1. Uses $t0.
rand_range:
        move  $t0, $a0
        li    $v0, 42
        li    $a0, 0
        syscall                         # random number 0 to $a1-1 in $a0
        addu  $v0, $a0, $t0
        jr    $ra

# pick_hue: $a0 = address of a 3-color table -> $v0 = one random color
# Changes $a0, $a1. Uses $t0.
pick_hue:
        move  $t0, $a0
        li    $v0, 42
        li    $a0, 0
        li    $a1, 3
        syscall
        sll   $a0, $a0, 2
        addu  $t0, $t0, $a0
        lw    $v0, 0($t0)
        jr    $ra

# draw_star: a plus sign, one pixel thick
# $a0 = center x, $a1 = center y, $a2 = arm length, $a3 = color
# Uses only $t registers.
draw_star:
        la    $t0, imageBuffer
        sll   $t1, $a1, 9               # y * 512
        addu  $t1, $t1, $a0             # + x
        sll   $t1, $t1, 2               # * 4 bytes
        addu  $t1, $t1, $t0             # address of the center pixel

        sll   $t2, $a2, 2               # arm * 4 bytes
        subu  $t3, $t1, $t2             # left end of the horizontal bar
        sll   $t4, $a2, 1
        addiu $t4, $t4, 1               # pixels in the bar
star_h:
        sw    $a3, 0($t3)
        addiu $t3, $t3, 4
        addiu $t4, $t4, -1
        bgtz  $t4, star_h

        sll   $t2, $a2, 11              # arm * 2048 bytes (one row = 2048)
        subu  $t3, $t1, $t2             # top end of the vertical bar
        sll   $t4, $a2, 1
        addiu $t4, $t4, 1
star_v:
        sw    $a3, 0($t3)
        addiu $t3, $t3, 2048
        addiu $t4, $t4, -1          
        bgtz  $t4, star_v
        jr    $ra










# ---------- Cat background art ----------
# draw_background_cats: soft pink background, then a grid of cats.
# 3 columns on each side of the diamond, 6 rows, middle column of each
# side shifted down by half a row (20 pixels).
draw_background_cats:
        addiu $sp, $sp, -16
        sw    $ra, 12($sp)
        sw    $s0, 8($sp)
        sw    $s1, 4($sp)
        sw    $s2, 0($sp)

        li    $a1, 0xFFE4EC             # soft pink background
        jal   fill_screen

        li    $s0, 0                    # column 0-5
cats_col:
        li    $s1, 0                    # row 0-5
cats_row:
        li    $a0, 0
        li    $a1, 4                    # random cat color 0-3
        jal   rand_range
        move  $s2, $v0

        sll   $t0, $s0, 2
        la    $t1, cat_col_x
        addu  $t1, $t1, $t0
        lw    $a0, 0($t1)               # x
        la    $t1, cat_col_dy
        addu  $t1, $t1, $t0
        lw    $t2, 0($t1)               # column's downward shift
        li    $t3, 40                   # row spacing
        mul   $t3, $s1, $t3
        addu  $t3, $t3, $t2
        addiu $a1, $t3, 12              # y = 12 + row * 40 + shift
        li    $a2, 1                    # pixel size
        move  $a3, $s2                  # color
        la    $v1, map_cat              # which map to draw
        jal   draw_map

        addiu $s1, $s1, 1
        li    $t0, 6
        blt   $s1, $t0, cats_row
        addiu $s0, $s0, 1
        li    $t0, 6
        blt   $s0, $t0, cats_col

        lw    $s2, 0($sp)
        lw    $s1, 4($sp)
        lw    $s0, 8($sp)
        lw    $ra, 12($sp)
        addiu $sp, $sp, 16
        jr    $ra




# ---------- Tree background art ----------
# draw_background_trees: light sky blue background, then a grid of trees.
# 3 columns on each side of the diamond, 6 rows, middle column of each
# side shifted down by half a row (20 pixels).
draw_background_trees:
        addiu $sp, $sp, -16
        sw    $ra, 12($sp)
        sw    $s0, 8($sp)
        sw    $s1, 4($sp)
        sw    $s2, 0($sp)

        li    $a1, 0xCFEFFF             # light sky blue
        jal   fill_screen

        li    $s0, 0                    # column 0-5
trees_col:
        li    $s1, 0                    # row 0-5
trees_row:
        li    $a0, 0
        li    $a1, 4                    # random tree color 0-3
        jal   rand_range
        move  $s2, $v0

        sll   $t0, $s0, 2
        la    $t1, tree_col_x
        addu  $t1, $t1, $t0
        lw    $a0, 0($t1)               # x
        la    $t1, tree_col_dy
        addu  $t1, $t1, $t0
        lw    $t2, 0($t1)               # column's downward shift
        li    $t3, 40                   # row spacing
        mul   $t3, $s1, $t3
        addu  $t3, $t3, $t2
        addiu $a1, $t3, 12              # y = 12 + row * 40 + shift
        li    $a2, 1                    # pixel size
        move  $a3, $s2                  # color
        la    $v1, map_tree             # which map to draw
        jal   draw_map

        addiu $s1, $s1, 1
        li    $t0, 6
        blt   $s1, $t0, trees_row
        addiu $s0, $s0, 1
        li    $t0, 6
        blt   $s0, $t0, trees_col

        lw    $s2, 0($sp)
        lw    $s1, 4($sp)
        lw    $s0, 8($sp)
        lw    $ra, 12($sp)
        addiu $sp, $sp, 16
        jr    $ra




# ---------- Dead face ----------
# $a0 = center x, $a1 = center y, $a2 = radius (about 20 looks good), $a3 = color
# Uses only $t registers and leaves $a0-$a3 alone.
draw_dead_face:
        mul   $t3, $a2, $a2             # radius squared
        addiu $t4, $a2, -2
        mul   $t4, $t4, $t4             # inner radius squared (2 pixel thick ring)
        subu  $t0, $zero, $a2           # dy = -radius
df_row:
        subu  $t1, $zero, $a2           # dx = -radius
df_col:
        mul   $t2, $t0, $t0
        mul   $t5, $t1, $t1
        addu  $t2, $t2, $t5             # dx*dx + dy*dy
        bgt   $t2, $t3, df_skip         # outside the circle
        blt   $t2, $t4, df_skip         # inside the hollow part
        addu  $t5, $a1, $t0             # y
        sll   $t5, $t5, 9               # y * 512
        addu  $t5, $t5, $a0
        addu  $t5, $t5, $t1             # + x
        sll   $t5, $t5, 2               # * 4 bytes
        la    $t6, imageBuffer
        addu  $t5, $t5, $t6
        sw    $a3, 0($t5)
df_skip:
        addiu $t1, $t1, 1
        ble   $t1, $a2, df_col
        addiu $t0, $t0, 1
        ble   $t0, $a2, df_row

        # eyes: two X shapes
        srl   $t7, $a2, 2               # radius / 4
        subu  $t6, $a1, $t7             # eye y = center y - radius/4
        addiu $t7, $t7, 2               # eye x offset from center
        subu  $t8, $a0, $t7             # start with the left eye
        li    $t9, 2                    # two eyes
df_eye:
        srl   $t4, $a2, 3               # X arm length
        subu  $t0, $zero, $t4           # i = -arm
df_x:
        addu  $t1, $t6, $t0             # diagonal \ : (ex+i, ey+i)
        sll   $t1, $t1, 9
        addu  $t1, $t1, $t8
        addu  $t1, $t1, $t0
        sll   $t1, $t1, 2
        la    $t2, imageBuffer
        addu  $t1, $t1, $t2
        sw    $a3, 0($t1)

        subu  $t1, $t6, $t0             # diagonal / : (ex+i, ey-i)
        sll   $t1, $t1, 9
        addu  $t1, $t1, $t8
        addu  $t1, $t1, $t0
        sll   $t1, $t1, 2
        la    $t2, imageBuffer
        addu  $t1, $t1, $t2
        sw    $a3, 0($t1)

        addiu $t0, $t0, 1
        ble   $t0, $t4, df_x
        addu  $t8, $a0, $t7             # switch to the right eye
        addiu $t9, $t9, -1
        bgtz  $t9, df_eye
        jr    $ra


        # dead faces art
        li    $a0, 196                  # center x
        li    $a1, 165                  # center y
        li    $a2, 20                   # radius
        li    $a3, 0xFFFFFF             # white
        jal   draw_dead_face
        li    $a0, 256
        jal   draw_dead_face
        li    $a0, 316
        jal   draw_dead_face



        lw    $s0, 0($sp)
        lw    $ra, 4($sp)
        addiu $sp, $sp, 8
        jr    $ra



# wait_for_enter: prints a hint, throws away any queued keys, then blocks
# until Enter is pressed. Leaf routine, uses only $t registers, $v0, $a0.
wait_for_enter:
        li    $t0, 0xffff0000           # receiver control address
we_flush:                               # discard keys mashed during game over
        lw    $t1, 0($t0)
        andi  $t1, $t1, 1
        beq   $t1, $zero, we_wait
        lw    $t2, 4($t0)
        j     we_flush

we_wait:
        lw    $t1, 0($t0)
        andi  $t1, $t1, 1
        beq   $t1, $zero, we_wait
        lw    $t2, 4($t0)
        andi  $t2, $t2, 0x00ff
        li    $t3, 10                   # '\n' (Enter in the MARS keyboard window)
        beq   $t2, $t3, we_done
        li    $t3, 13                   # '\r', just in case
        beq   $t2, $t3, we_done
        j     we_wait                   # ignore everything else
we_done:
        jr    $ra
