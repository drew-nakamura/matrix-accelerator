# OTTER Multi-Cycle CPU

An implementation of the **OTTER multi-cycle CPU** architecture for the 32-bit RISC-V instruction set architecture (ISA).

## Overview

This repository contains my implementation of an OTTER-based multi-cycle CPU. The processor executes 32-bit RISC-V instructions over multiple clock cycles rather than completing each instruction in one cycle.

## Architecture

The CPU operates through these primary stages:

1. **Instruction Fetch** — retrieves the next instruction from instruction memory.
2. **Execute** — performs the required arithmetic, logic, address calculation, branch, control operation, and sets write enable for store inst(Dual Port Mem).
3. **Writeback** — writes back to a register.

## Memory Organization

The CPU uses a **64K × 8-bit** memory organization. Its memory map contains regions for:

- **Instruction memory**
- **Data memory**
- **Stack memory**
- **Unused / reserved memory**
- **Memory-mapped I/O**

## FPGA Target

This CPU was primarily used inside a wrapper targeting the **Digilent Basys 3** FPGA board.

The wrapper module and other FPGA-board-specific modules are intentionally not included in this repository because I did not contribute to their implementation.

## Attribution

- The **OTTER architecture** was originally designed by Cal Poly professors.
- The **CPU modules** in this repository were implemented by **Drew Nakamura**, unless noted otherwise.
- The included **memory module** was not created by Drew Nakamura; it is included only for use with the CPU.