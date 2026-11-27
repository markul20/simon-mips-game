# COMP 3350 Final Project - Simon
# Team: A: Meghan Williams  B: Hunter Goza  C: Marcel Kulik  D: Sujay Baskiyar  E: Arib Alam

.data
imageBuffer:    .space 0x80000      # display memory, keep this first

sequence:       .space 400
seq_len:        .word 0
score:          .word 0

.text
.globl main

# ---------- Person A: main loop and game states ----------
main:
        li    $v0, 10
        syscall

# ---------- Person B: display ----------

# ---------- Person C: sequence and timing ----------

# add_random_step: add one random square (0-3) to the end of sequence.
# Uses sequence and seq_len. Does nothing if the array is full (100 steps).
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

# get_delay: flash time in milliseconds, returned in $v0.
# 600 ms at score 0, 40 ms shorter per point, never below 150 ms.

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

# ---------- Person E: score and feedback ----------
