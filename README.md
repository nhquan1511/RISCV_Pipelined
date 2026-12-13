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
- Static Predict-Not-Taken branch prediction. (Flush when mispredict)
- Branch and jump resolution in the ID stage.
- Hazard detection with a one-cycle load-use stall.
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

Both CPU architectures were compiled using the same FPGA device,
Quartus Prime Pro edition, and memory capacity to ensure a
fair comparison.

| Metric | Single-Cycle | 5-Stage Pipelined |
|---|---:|---:|
| Maximum Clock Frequency (Fmax) | 77.46 MHz | 97.56 MHz |
| Minimum Clock Period | 12.91 ns | 10.25 ns |
| Theoretical Maximum IPC | 1.00 | 1.00 |

### Performance Improvements

- Maximum clock frequency increased by **25.95%**.
- Minimum clock period reduced by **20.60%**.

The five-stage pipelined architecture achieves a higher clock
frequency by dividing instruction execution into smaller stages,
reducing the critical path delay.

### Performance Considerations

The actual performance of the pipelined CPU depends on the
instruction workload, data hazards, load-use stalls, and branch
mispredictions.

To outperform the single-cycle CPU at their respective maximum
clock frequencies, the pipelined CPU requires an average IPC
greater than 0.794.

The IPC of 0.63 obtained from the `isa_4b.hex` test suite is
workload-specific. This test suite is designed for functional
verification rather than performance benchmarking and contains
frequent control-flow instructions.

## Future Improvements

- Dynamic branch prediction.
- Pipeline performance optimization.
- Synthesis and timing analysis.
