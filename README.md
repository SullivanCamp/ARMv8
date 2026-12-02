# ARMv8 Single-Cycle Processor

A Verilog implementation of a single-cycle processor for a subset of ARMv8 instructions. The datapath connects a 64-bit ALU and register file to instruction and data memories, immediate extension, and next-PC logic. The decoder includes register arithmetic and logic, immediate add and subtract, load and store, unconditional branch, compare-and-branch-on-zero, and MOVZ.

I built this project across several labs for ECEN 350 at Texas A&M University.

## Source files

| Files | Role |
| --- | --- |
| `SingleCycleProc.v`, `SingleCycleControl.v` | Datapath and instruction decoder |
| `ArmV8.v`, `ALU.v`, `SignExtender.v`, `NextPC.v` | Register file, ALU, immediate handling, and next-PC logic |
| `InstructionMemory.v`, `DataMemory.v` | Embedded test program and simulation data memory |
| `Gates.v`, `Mux.v` | Standalone component exercises |
| `*Test.v` | Processor, control, and component testbenches |

## Simulation

With Icarus Verilog installed, build and run the processor testbench from the repository root:

```sh
iverilog -g2012 -s SingleCycleProcTest_v -o singlecycle.vvp SingleCycleProcTest.v SingleCycleProc.v SingleCycleControl.v ArmV8.v ALU.v SignExtender.v NextPC.v InstructionMemory.v DataMemory.v
vvp singlecycle.vvp
```

The simulation writes `singlecycle.vcd`. The checked-in testbench starts its second program at `0x34`, while the corresponding instructions in `InstructionMemory.v` begin at `0x48`. That program also contains MOVK instructions, which the current decoder does not implement.

To run a standalone component test, select its testbench top and its source file:

```sh
iverilog -g2012 -s NextPClogic_tb -o nextpc.vvp NextPCTest.v NextPC.v
vvp nextpc.vvp
```
