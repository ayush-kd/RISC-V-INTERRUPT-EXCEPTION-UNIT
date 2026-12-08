# RISC-V Interrupt and Exception Handling Unit

## Overview
A simplified Interrupt and Exception Handling Unit for a RISC-V processor, designed using Verilog HDL. The project demonstrates interrupt generation, priority selection, exception detection and trap handling through modular RTL design.

## Features
- Timer, software and external interrupt generation.
- Pending register to maintain interrupt requests.
- Interrupt enable logic.
- Priority encoder with the order: External > Software > Timer.
- Exception detection for illegal instruction, ECALL and breakpoint.
- Separate interrupt and exception Finite State Machines (FSMs).
- CSR trap registers: `mepc`, `mcause`, `mtval` and `mtvec`.
- Top-level integration of all functional modules.

## Architecture
**Interrupt Path:**

Timer / Software / External Interrupts → Pending Register → Enable Logic → Priority Encoder → Interrupt FSM

**Exception Path:**

Exception Inputs → Exception Detection → Exception FSM

Both paths connect to the CSR Trap Logic, which generates the trap-related outputs.

## Modules
- `timer_interrupt.v`
- `software_interrupt.v`
- `external_interrupt.v`
- `pending_register.v`
- `enable_logic.v`
- `priority_encoder.v`
- `exception_detection.v`
- `interrupt_fsm.v`
- `exception_fsm.v`
- `csr_trap_logic.v`
- `interrupt_exception_unit.v`

## Simulation and Verification
The design was simulated using Xilinx Vivado.

The following six scenarios were tested:
1. Timer Interrupt
2. Software Interrupt
3. External Interrupt
4. Illegal Instruction Exception
5. ECALL Exception
6. Breakpoint Exception

**Result:** All six test scenarios passed in functional simulation.

## Tools and Technologies
- Verilog HDL
- Xilinx Vivado
- RTL Design
- FSM Design
- Functional Simulation

## Project Scope
This project is an educational implementation of a simplified RISC-V interrupt and exception handling subsystem. It does not implement a complete RISC-V processor.
