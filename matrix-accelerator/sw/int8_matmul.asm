# ============================================================
# 4x4 int8 matrix multiplication
# DMEM information inside of RTL!
# We can fit 4 int8 values in a 32 bit word, so each word has 4 values
# Output matrix is int32, so total for 16 words for the output
# so the dumped .data segment starts there:
#   Input Matrix A : 0x00010000 - 0x0001000F 4 words total
#   Input Matrix B : 0x00010010 - 0x0001001F 4 words total
#   Output Matrix C : 0x00010020 - 0x0001005F 16 words total
#
# Expected Output Matrix C:
#   13  18  17  25
#   37  42  41  57
#   61  66  65  89
#   85  90  89 121
# ============================================================

.data
A:  .byte  1,  2,  3,  4        # 0x00010000  row 0: A0  A1  A2  A3
    .byte  5,  6,  7,  8        # 0x00010004  row 1: A4  A5  A6  A7
    .byte  9, 10, 11, 12        # 0x00010008  row 2
    .byte 13, 14, 15, 16        # 0x0001000C  row 3
B:  .byte  1,  0,  2,  1        # 0x00010010  row 0: B0  B1  B2  B3
    .byte  3,  1,  0,  2        # 0x00010014  row 1
    .byte  2,  4,  1,  0        # 0x00010018  row 2
    .byte  0,  1,  3,  5        # 0x0001001C  row 3
C:  .space 64                   # 0x00010020  results, 16 words

.text
main:
    li   t0, 0x11001000         # Systolic Control Status register and starting offset of Systolic MMIO Control

    li   t1, 0x00010000         # Input Matrix A address
    sw   t1, 4(t0)              # MMIO make input Matrix A address

    li   t1, 0x00010010         # Input Matrix B address
    sw   t1, 8(t0)              # MMIO make input Matrix B address 

    li   t1, 0x00010020         # Output Matrix C address
    sw   t1, 12(t0)             # MMIO make output memory address 

    li   t1, 1
    sw   t1, 0(t0)              # MMIO start, sends high to status reg

done:
    j    done                   # Infinate loop after done