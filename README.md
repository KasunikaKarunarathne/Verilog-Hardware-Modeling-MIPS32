# Verilog Hardware Modeling & MIPS32 Processor Practice

A collection of Verilog-HDL hardware modules, testbenches, and a 5-stage pipelined **MIPS32** processor built while studying digital system design and hardware modeling with Verilog.

## Project Structure

```text
.
├── alu.v / alu-test.v                  # Combinational ALU module & testbench
├── mux.v / mux-test.v                  # Multiplexer module & testbench
├── xor.v / xor-test.v                  # XOR gate module & testbench
├── parity.v / parity-test.v            # Parity generator/checker & testbench
├── swap.v / swap-test.v                # Non-blocking register swap demonstration
├── example.v / example-test.v          # Introductory Verilog logic example
├── latch.v / latch-test.v              # Level-sensitive latch & testbench
├── ripple_counter.v                    # Asynchronous ripple counter
├── mul.v / mul-test.v                  # Iterative multiplier (datapath + FSM controller)
├── GCD/                                # Greatest Common Divisor (datapath + controller FSM)
│   ├── gcd.v
│   └── gcd-test.v
├── Booth_mult/                         # 16-bit Booth Multiplier (datapath + controller FSM)
│   ├── booth.v
│   └── booth-tets.v
├── ram/                                # 1024 x 8 Static RAM module & testbench
│   ├── ram.v
│   └── ram-test.v
├── reg_bank/                           # 32 x 32 Dual-Read-Port Register File & testbench
│   ├── reg_bank.v
│   └── reg_bank-test.v
├── pipeline/                           # Pipelined datapath examples (single & two-phase clocks)
│   ├── pipe_ex.v / pipe-test.v
│   └── pipe_ex2.v / pipe2-test.v
├── switch/                             # Switch-level CMOS 4:1 MUX using tranif0/tranif1
│   ├── cmos_mux.v
│   └── cmos_mux-test.v
└── MIPS32/                             # 5-Stage Pipelined MIPS32 Processor & testbench
    ├── pipe_MIPS32.v
    └── mips32-test.v
```

## Highlights

### 1. Datapath + Controller Architectures
* **Iterative Multiplier (`mul.v`)**: Repeated-addition multiplier with shared input bus, `PIPO` registers, counter, and Moore FSM controller.
* **GCD Engine (`GCD/gcd.v`)**: Euclidean subtraction-based GCD processor with comparator (`lt`, `gt`, `eq`), subtractor, MUXes, and controller FSM.
* **Booth Multiplier (`Booth_mult/booth.v`)**: 16-bit signed multiplication datapath with arithmetic shift registers, `QM1` flip-flop, add/sub ALU, and counter.

### 2. Memory & Register Files
* **Static RAM (`ram/ram.v`)**: 1024-word × 8-bit RAM with chip select (`cs`), write enable (`wr`), and asynchronous read.
* **Register Bank (`reg_bank/reg_bank.v`)**: 32 × 32-bit register file with two simultaneous read ports, one synchronous write port, and synchronous reset.

### 3. Pipelining & 5-Stage MIPS32 Processor (`MIPS32/pipe_MIPS32.v`)
* Implements a 5-stage pipeline (**IF → ID → EX → MEM → WB**) clocked by a two-phase non-overlapping clock (`clk1`, `clk2`).
* **Supported Instructions:**
  * **R-Type ALU:** `ADD`, `SUB`, `AND`, `OR`, `SLT`, `MUL`
  * **I-Type ALU:** `ADDI`, `SUBI`, `SLTI`
  * **Memory:** `LW`, `SW`
  * **Branch & Control:** `BEQZ`, `BNEQZ`, `HLT`
* Hardwires `R0` (`5'b00000`) to constant `0` and uses `TAKEN_BRANCH` squashing to prevent wrong-path register/memory writes.

## How to Simulate

All modules are tested using **Icarus Verilog (`iverilog` / `vvp`)** and **GTKWave**.

```bash
# Example: Simulate the 5-stage pipelined MIPS32 processor
cd MIPS32
iverilog -o mips32 pipe_MIPS32.v mips32-test.v
vvp mips32

# View generated waveform
gtkwave mips.vcd
```

```bash
# Example: Simulate the 32x32 Register File
cd reg_bank
iverilog -o reg_bank reg_bank.v reg_bank-test.v
vvp reg_bank
```

## Author
**Nethmini Karunarathne** (`e20189@eng.pdn.ac.lk`)  
Department of Computer Engineering, University of Peradeniya
