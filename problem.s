# Julian Olivier -- 26/11/2026
# function main -- written by Julian Oliver

# Register use:
# $a0 syscall parameter
# $v0 syscall parameter
# $f0 exp and syscall return value
# $f12 exp and syscall parameter

.text
.globl main

main:
    la $a0, arr
    li $a1, 4
    jal find_sum

done:
    mtc1 $v0, $f12
    li $v0,2
    syscall

exit:
    li $v0,10
    syscall


# fucntion appcos -- written by Julian Olivier -- 26/11/2026
# Approximates the value of cos(x) using taylor series up to the nth term
# General formula: Sigma from 0 to infinity: (-1)^n  * (x^2n )/ (2n)! 
# Register use:
# $a0 stores x (s-floating point) 
# $a1 stores the number of terms used for the approximation (n) (int)
# $v0 stores the output value/approximation of cosx
# f0 stores the value of x
# f1 stores the value of n
# f3 holds carrying value of approximation
# f4 carries the current iteration of the loop (k)
# f5 carries the current term of the Taylor series
# f6 stores -(x^2)
# f7, f8 temporary registers for denominator (2k - 1) * 2k
# f21 stores const 1.0

appcos:
    li.s $f3, 0.0           # default return 0.0 if n <= 0
    beq $zero, $a1, appcosdone

    mtc1 $a0, $f0           # f0 gets x
    mtc1 $a1, $f1           # f1 gets n
    cvt.s.w $f1, $f1        # convert integer n to float

    li.s $f21, 1.0          # const 1.0
    li.s $f3, 1.0           # sum = 1.0 (k = 0 term)
    li.s $f5, 1.0           # current term = 1.0
    li.s $f4, 1.0           # k = 1.0 (start loop at k = 1)
    mul.s $f6, $f0, $f0     # f6 = x^2
    neg.s $f6, $f6          # f6 = -(x^2)

appcosloop:
    c.lt.s $f4, $f1         # while k < n
    bc1f appcosdone         # exit loop when k >= n

    add.s $f7, $f4, $f4     # f7 = 2k
    sub.s $f8, $f7, $f21    # f8 = 2k - 1
    mul.s $f7, $f7, $f8     # f7 = (2k - 1) * 2k

    mul.s $f5, $f5, $f6     # term = term * (-x^2)
    div.s $f5, $f5, $f7     # term = term / ((2k - 1) * 2k)
    add.s $f3, $f3, $f5     # sum += term

    add.s $f4, $f4, $f21    # incrementing loop counter (k += 1.0)
    j appcosloop            # loop

appcosdone:
    mfc1 $v0, $f3
    jr $ra


# function find_sum -- written by Julian Olivier -- 27/11/2026
# Finds the sum of cos(x) where x is an array of values.
# Register use:
# $a0: starting address of an array of single-precision floats (and x parameter for appcos)
# $a1: length of the array (int) (and n = 30 parameter for appcos)
# $v0: output (summation of all cos approximations) and return value from appcos
# $s0: saved starting address of the array
# $s1: saved length of the array
# $s2: loop counter (k)
# $t0: temporary byte offset (4k) and element address
# $sp: stack pointer (saves/restores $ra)
# $ra: return address
# $f1: temporary float register for appcos(x) return value
# $f22: running sum of all cos(x) approximations

find_sum:
    addi $sp, $sp, -4               # allocate stack space
    sw $ra, 0($sp)                  # store return address on stack

    li.s $f22, 0.0                  # set sum = 0.0
    beq $zero, $a1, find_sum_done   # if length of array == 0, skip loop

    move $s0, $a0                   # $s0 = $a0 to avoid overwriting
    move $s1, $a1                   # $s1 = $a1

    li $a1, 30                      # parameter for appcos (n = 30)
    li $s2, 0                       # loop counter (k = 0)

find_sum_loop:
    beq $s2, $s1, find_sum_done     # if k == length, end loop

    mul $t0, $s2, 4                 # $t0 = 4k
    add $t0, $t0, $s0               # $t0 = 4k + starting address of array
    lw $a0, 0($t0)                  # $a0 = x

    jal appcos                      # call appcos and save return address in $ra

    mtc1 $v0, $f1                   # move output of appcos to floating register
    add.s $f22, $f22, $f1           # $f22 = $f22 + appcos(x)

    addi $s2, $s2, 1                # k = k + 1
    j find_sum_loop

find_sum_done:
    mfc1 $v0, $f22                  # $v0 = sum

    lw $ra, 0($sp)                  # restore original $ra value
    addi $sp, $sp, 4                # restore stack pointer

    jr $ra

.data
arr:
    .float 1.1, 0.1, 0.2, 3.1



