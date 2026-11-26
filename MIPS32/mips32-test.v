// ----------------------------------------------------
// FILE NAME: mips32-test.v
// TYPE: Testbench
// DEPARTMENT: Computer Engineering
// AUTHOR: Nethmini Karunarathne
// ----------------------------------------------------
// Release history
// VERSION DATE AUTHOR DESCRIPTION
// 1.0 23/11/2026 Nethmini Karunarathne Initial testbench for 5-stage MIPS32
// ----------------------------------------------------
// KEYWORDS: MIPS32 testbench, pipeline simulation, arithmetic test
// ----------------------------------------------------
// PURPOSE: Verify ADDI, ADD, and HLT execution on the 5-stage pipelined MIPS32 CPU
// ----------------------------------------------------

module test_mips32;
    reg clk1, clk2; // Two-phase non-overlapping clocks
    integer k;      // Loop counter for register initialization & display
    
    wire [31:0] R1 = mips.Reg[1];
    wire [31:0] R2 = mips.Reg[2];
    wire [31:0] R3 = mips.Reg[3];
    wire [31:0] R4 = mips.Reg[4];
    wire [31:0] R5 = mips.Reg[5];

    // Instantiate the 5-stage pipelined MIPS32 processor
    pipe_MIPS32 mips (clk1, clk2);

    // ------------------------------------------------
    // Two-Phase Non-Overlapping Clock Generator
    // ------------------------------------------------
    initial begin
        clk1 = 0; clk2 = 0;
        repeat (20) // Generate 20 full two-phase clock cycles
            begin
                #5 clk1 = 1; #5 clk1 = 0; // Phase 1 pulse (IF, EX, WB stages)
                #5 clk2 = 1; #5 clk2 = 0; // Phase 2 pulse (ID, MEM stages)
            end
    end

    // ------------------------------------------------
    // Register File & Instruction Memory Initialization
    // ------------------------------------------------
    initial
        begin
            // Initialize registers R0..R30 with their index values
            for (k = 0; k < 31; k = k + 1)
                mips.Reg[k] = k;

            // Load test program into instruction memory (Mem)
            mips.Mem[0] = 32'h2801000a; // ADDI R1, R0, 10   -> R1 = 0 + 10 = 10
            mips.Mem[1] = 32'h28020014; // ADDI R2, R0, 20   -> R2 = 0 + 20 = 20
            mips.Mem[2] = 32'h28030019; // ADDI R3, R0, 25   -> R3 = 0 + 25 = 25
            // mips.Mem[3] = 32'h0ce77800; // OR   R15, R7, R7  -> Dummy instruction (NOP for data hazard)
            // mips.Mem[4] = 32'h0ce77800; // OR   R15, R7, R7  -> Dummy instruction (NOP for data hazard)
            mips.Mem[3] = 32'h00222000; // ADD  R4, R1, R2   -> R4 = 10 + 20 = 30
            mips.Mem[4] = 32'h0ce77800; // OR   R15, R7, R7  -> Dummy instruction (NOP for data hazard)
            mips.Mem[5] = 32'h00832800; // ADD  R5, R4, R3   -> R5 = 30 + 25 = 55
            mips.Mem[6] = 32'hfc000000; // HLT               -> Stop execution

            // Reset processor control flags and Program Counter
            mips.HALTED       = 0;
            mips.PC           = 0;
            mips.TAKEN_BRANCH = 0;

            // Wait for pipeline to finish executing and print R0..R5
            #280
            for (k = 0; k < 6; k = k + 1)
                $display ("R%1d - %2d", k, mips.Reg[k]);
        end

    // ------------------------------------------------
    // Waveform Dump & Simulation End
    // ------------------------------------------------
    initial
        begin
            $dumpfile ("mips.vcd");      // Save waveform to mips.vcd for GTKWave
            $dumpvars (0, test_mips32);  // Dump all signals recursively
            #300 $finish;                // End simulation at t = 300
        end
endmodule
