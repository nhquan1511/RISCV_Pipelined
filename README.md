# RISC-V 5-Stage Pipelined CPU

A 32-bit RISC-V CPU designed in SystemVerilog, developed from a single-cycle implementation into a five-stage pipelined architecture.

## Architecture

The processor consists of five pipeline stages:

- **IF (Instruction Fetch):** Fetches instructions and updates the program counter.
- **ID (Instruction Decode):** Decodes instructions, reads registers, and resolves branches and jumps.
- **EX (Execute):** Performs ALU operations and calculates memory addresses.
- **MEM (Memory Access):** Handles load and store operations.
- **WB (Write Back):** Writes results back to the register file.

## Features

- RV32I integer instruction support.
- Static Predict-Not-Taken branch prediction.
- Branch and jump resolution in the ID stage.
- Pipeline flushing on branch misprediction.
- Data forwarding to both ID and EX stages.
- Hazard detection with a one-cycle load-use stall.
- MEM-stage load-data forwarding.
- Separate instruction and data memories to avoid structural hazards.
- Misaligned memory access support, including accesses across two memory words.
- Memory-mapped I/O.

## Tools

- SystemVerilog: RTL design.
- Synopsys VCS: Functional simulation.
- Synopsys Verdi: Waveform analysis and debugging.

## Verification

All tests in the `isa_4b.hex` test suite passed successfully.

- [x] Arithmetic instructions
- [x] Logical instructions
- [x] Shift instructions
- [x] Branch instructions
- [x] Jump instructions
- [x] Load/store instructions
- [x] Misaligned memory accesses

## Simulation Results

| Metric | Result |
|---|---:|
| Total Clock Cycles | 7,629 |
| Total Instructions Executed | 4,825 |
| Total Branch/Control Instructions | 1,777 |
| Total Branch Mispredictions | 1,624 |
| Instructions Per Cycle (IPC) | 0.63 |
| Cycles Per Instruction (CPI) | 1.58 |
| Branch Misprediction Rate | 91.39% |

The branch misprediction rate is specific to the ISA test workload, which contains frequent jump instructions for function calls and printing test results.

## Performance Comparison: Single-Cycle vs. Pipelined CPU

| Metric | Single-Cycle | 5-Stage Pipelined |
|---|---:|---:|
| Maximum Clock Frequency (Fmax) | 43 MHz | 94.95 MHz |
| Minimum Clock Period | 23.26 ns | 10.53 ns |
| Cycles Per Instruction (CPI) | 1.00 | 1.58 |
| Instructions Per Cycle (IPC) | 1.00 | 0.63 |
| Estimated Throughput | 43.00 MIPS | 60.05 MIPS |

### Performance Improvements

- **Maximum clock frequency:** 2.21× higher (+120.8%).
- **Minimum clock period:** Reduced by 54.7%.
- **Instruction throughput:** 1.40× higher (+39.7%).

The five-stage pipelined architecture achieves a higher
clock frequency by dividing instruction execution into
smaller stages.

However, load-use stalls and branch mispredictions reduce
the IPC below the theoretical maximum of 1.0.

### Measurement Conditions

- Timing analysis: Quartus Prime Timing Analyzer.
- Functional simulation: Synopsys VCS.
- Test program: isa_4b.hex.
- Workload: 4,825 instructions.
- Branch prediction: Static Predict-Not-Taken.

Throughput and execution time are estimated using the
reported Fmax and simulated instruction counts, assuming
one cycle per instruction for the single-cycle CPU.
Full timing closure has not yet been confirmed.

## Future Improvements

- Dynamic branch prediction.
- Pipeline performance optimization.
- Synthesis and timing analysis.
