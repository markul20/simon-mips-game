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

# ---------- Person D: input and checking ----------

# ---------- Person E: score and feedback ----------
