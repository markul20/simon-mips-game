# COMP 3350 Final Project - Simon
# Team: A: Meghan Williams  B: Hunter Goza  C: Marcel Kulik  D: Sujay Baskiyar  E: Arib Alam
# Display: Unit width in pixels: 1, Unit height in pixels: 1, Display width in pixels: 512, Display height in pixels: 256, Base address for display: 0x10010000

.data
imageBuffer:    .space 0x80000      # display memory, keep this first

sequence:       .space 400
seq_len:        .word 0
score:          .word 0

.text
.globl main

# ---------- Person A: main loop and game states ----------
main:
start:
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
	j player_input
	
player_input:
	# player repeats the sequence
	# if all correct: add_step
	# if wrong: game_over
	jal check_player_input
	beq $v0, $zero, game_over
	lw $t0, score
	addiu $t0, $t0, 1 # add 1 to score
	sw $t0, score
	j add_step
	
game_over:
	# show game over, then fall through to exit
	jal show_game_over
        li    $v0, 10
        syscall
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
light_square:
        beq   $a0, $zero, ls_w
        li    $t0, 1
        beq   $a0, $t0, ls_a
        li    $t0, 2
        beq   $a0, $t0, ls_s
        li    $a1, 0x004DFF           # d: bright blue
        j     sq_fill
ls_w:   li    $a1, 0x00FF00           # w: bright green
        j     sq_fill
ls_a:   li    $a1, 0xFF0000           # a: bright red
        j     sq_fill
ls_s:   li    $a1, 0xFFFF00           # s: bright yellow
        j     sq_fill

# Draws the square in its dim color.
dim_square:
        beq   $a0, $zero, dm_w
        li    $t0, 1
        beq   $a0, $t0, dm_a
        li    $t0, 2
        beq   $a0, $t0, dm_s
        li    $a1, 0x00124D           # d: dim blue
        j     sq_fill
dm_w:   li    $a1, 0x004D00           # w: dim green
        j     sq_fill
dm_a:   li    $a1, 0x4D0000           # a: dim red
        j     sq_fill
dm_s:   li    $a1, 0x4D4D00           # s: dim yellow
        j     sq_fill

# Fills that square's 80x80 area.
sq_fill:
        beq   $a0, $zero, sf_w
        li    $t0, 1
        beq   $a0, $t0, sf_a
        li    $t0, 2
        beq   $a0, $t0, sf_s
        li    $t1, 316                # d: x
        li    $t2, 88                 # d: y
        j     sf_go
sf_w:   li    $t1, 216
        li    $t2, 10
        j     sf_go
sf_a:   li    $t1, 116
        li    $t2, 88
        j     sf_go
sf_s:   li    $t1, 216
        li    $t2, 166
sf_go:
        la    $t0, imageBuffer
        sll   $t2, $t2, 9              # y * 512
        addu  $t2, $t2, $t1            # + x
        sll   $t2, $t2, 2              # * 4 bytes
        addu  $t0, $t0, $t2
        li    $t3, 80                  # rows
sf_row:
        move  $t5, $t0
        li    $t4, 80                  # columns
sf_col:
        sw    $a1, 0($t5)
        addiu $t5, $t5, 4
        addiu $t4, $t4, -1
        bgtz  $t4, sf_col
        addiu $t0, $t0, 2048           # next row (512 * 4)
        addiu $t3, $t3, -1
        bgtz  $t3, sf_row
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
        lw    $s2, 0($t0)               # square index for this step

        move  $a0, $s2
        jal   light_square              # (B)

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
        lw    $s3, 0($t0)          # expected square

        move  $a0, $s2
        jal   light_square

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

.data
msg_over:       .asciiz "GAME OVER! Final score: "
msg_nl:         .asciiz "\n"

.text

# show_game_over: game over screen
# Flashes the whole display red 3 times, leaves it dark red with one
# white block per point scored, and prints the final score to the console.
# Uses only $t registers plus $s0 (saved), so it is safe to call from game_over.
show_game_over:
        addiu $sp, $sp, -8
        sw    $ra, 4($sp)
        sw    $s0, 0($sp)

        li    $s0, 3                    # number of flashes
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

        li    $a1, 0x4D0000             # final background: dark red
        jal   fill_screen
        jal   draw_score_bar

        # print the final score to the console
        li    $v0, 4
        la    $a0, msg_over
        syscall
        li    $v0, 1
        lw    $a0, score
        syscall
        li    $v0, 4
        la    $a0, msg_nl
        syscall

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

# draw_score_bar: one 10x10 white block per point (max 36), row at y = 120
# Blocks are 14 pixels apart, starting at x = 4.
draw_score_bar:
        lw    $t0, score
        li    $t1, 36
        ble   $t0, $t1, bar_ok
        move  $t0, $t1                  # cap so it fits on screen
bar_ok:
        li    $t2, 0                    # block index
bar_loop:
        bge   $t2, $t0, bar_done

        li    $t3, 14
        mul   $t3, $t2, $t3
        addiu $t3, $t3, 4               # x = 4 + index * 14

        la    $t4, imageBuffer
        li    $t5, 120                  # y
        sll   $t5, $t5, 9               # y * 512
        addu  $t5, $t5, $t3             # + x
        sll   $t5, $t5, 2               # * 4 bytes
        addu  $t4, $t4, $t5

        li    $t6, 10                   # rows
bar_row:
        move  $t7, $t4
        li    $t8, 10                   # columns
bar_col:
        li    $t9, 0xFFFFFF
        sw    $t9, 0($t7)
        addiu $t7, $t7, 4
        addiu $t8, $t8, -1
        bgtz  $t8, bar_col
        addiu $t4, $t4, 2048            # next row (512 * 4)
        addiu $t6, $t6, -1
        bgtz  $t6, bar_row

        addiu $t2, $t2, 1
        j     bar_loop
bar_done:
        jr    $ra

