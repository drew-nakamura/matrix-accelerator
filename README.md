# matrix-accelerato
Drew &amp; Mariella's Matrix-Accelerator
CPU: Pipelined RV32I
Interface: Simple memory mapped
Systolic Array: MMIO controlled in software and FSM.

How to Use:
  Load start of mat A addr to 0x11001004
  Load start if mat B addr to 0x11001008
  Load outpout mat addr to    0x1100100C
  Load any value to           0x11001000 to begin 


## AI Use Disclosure

AI assistance was used **only** for the original CPU verification.

All CPU RTL was written by hand. AI did not write any RTL.

AI was not used for the systolic array. All of its RTL and verification are written by hand, with no AI-generated tests, assertions or scripts.
