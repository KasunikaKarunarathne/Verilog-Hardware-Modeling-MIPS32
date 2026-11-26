// ----------------------------------------------------
// FILE NAME: pipe_MIPS32.v
// TYPE: module
// DEPARTMENT: Computer Engineering
// AUTHOR: Nethmini Karunarathne
// ----------------------------------------------------
// Release history
// VERSION DATE AUTHOR DESCRIPTION
// 1.0 23/11/2026  5-stage Pipelined MIPS32 processor
// ----------------------------------------------------
// KEYWORDS: MIPS32, pipelined CPU, 5-stage pipeline, ALU
// ----------------------------------------------------
// PURPOSE: Implementation of a 5-stage pipelined MIPS32 CPU
// ----------------------------------------------------

module pipe_MIPS32 (clk1, clk2);
    input clk1, clk2; // Two-phase non-overlapping clock

    // ------------------------------------------------
    // Pipeline Registers & Memory
    // ------------------------------------------------
    reg [31:0] PC;          // Program Counter: points to current instruction address
    reg [31:0] IF_ID_IR;    // IF/ID Instruction Register: holds fetched 32-bit instruction
    reg [31:0] IF_ID_NPC;   // IF/ID Next Program Counter: holds (PC + 1)

    reg [31:0] ID_EX_IR;    // ID/EX Instruction Register
    reg [31:0] ID_EX_NPC;   // ID/EX Next Program Counter
    reg [31:0] ID_EX_A;     // ID/EX Operand A: value read from register rs
    reg [31:0] ID_EX_B;     // ID/EX Operand B: value read from register rt
    reg [31:0] ID_EX_Imm;   // ID/EX Immediate: 16-bit sign-extended immediate value
    reg [2:0]  ID_EX_type, EX_MEM_type, MEM_WB_type; // Instruction category encoding

    reg [31:0] EX_MEM_IR;     // EX/MEM Instruction Register
    reg [31:0] EX_MEM_ALUOut; // EX/MEM ALU Output: arithmetic/logic result or effective memory address
    reg [31:0] EX_MEM_B;      // EX/MEM Register B: data to be written to memory for store instructions
    reg        EX_MEM_cond;   // EX/MEM Condition flag: 1 if condition met (for branch decisions)

    reg [31:0] Reg [31:0];    // General-Purpose Register File: 32 registers, each 32-bit wide (R0 to R31)
    reg [31:0] Mem [0:1023];  // Main Memory: 1024 words, each 32-bit wide

    reg [31:0] MEM_WB_IR;     // MEM/WB Instruction Register
    reg [31:0] MEM_WB_ALUOut; // MEM/WB ALU Output: passed from EX/MEM for ALU write-back
    reg [31:0] MEM_WB_LMD;    // MEM/WB Load Memory Data: data loaded from Mem for LW instructions

    // ------------------------------------------------
    // Opcode Parameters & Function Definitions
    // ------------------------------------------------
    // Register-Register ALU Operations:
    parameter ADD   = 6'b000000; // ADD   : Add                    (R[rd] = R[rs] + R[rt])
    parameter SUB   = 6'b000001; // SUB   : Subtract               (R[rd] = R[rs] - R[rt])
    parameter AND   = 6'b000010; // AND   : Bitwise Logical AND    (R[rd] = R[rs] & R[rt])
    parameter OR    = 6'b000011; // OR    : Bitwise Logical OR     (R[rd] = R[rs] | R[rt])
    parameter SLT   = 6'b000100; // SLT   : Set on Less Than       (R[rd] = (R[rs] < R[rt]) ? 1 : 0)
    parameter MUL   = 6'b000101; // MUL   : Multiply               (R[rd] = R[rs] * R[rt])

    // Control / Halt:
    parameter HLT   = 6'b111111; // HLT   : Halt                   (Terminates CPU execution)

    // Memory Access Operations (Load / Store):
    parameter LW    = 6'b001000; // LW    : Load Word              (R[rt] = Mem[R[rs] + Imm])
    parameter SW    = 6'b001001; // SW    : Store Word             (Mem[R[rs] + Imm] = R[rt])

    // Register-Immediate ALU Operations:
    parameter ADDI  = 6'b001010; // ADDI  : Add Immediate          (R[rt] = R[rs] + Imm)
    parameter SUBI  = 6'b001011; // SUBI  : Subtract Immediate     (R[rt] = R[rs] - Imm)
    parameter SLTI  = 6'b001100; // SLTI  : Set on Less Than Imm   (R[rt] = (R[rs] < Imm) ? 1 : 0)

    // Branch Instructions:
    parameter BNEQZ = 6'b001101; // BNEQZ : Branch if Not Equal to Zero (if (R[rs] != 0) PC = branch target)
    parameter BEQZ  = 6'b001110; // BEQZ  : Branch if Equal to Zero     (if (R[rs] == 0) PC = branch target)

    // ------------------------------------------------
    // Instruction Type Encodings (used to classify instructions in ID stage)
    // ------------------------------------------------
    parameter RR_ALU = 3'b000; // Register-Register ALU operation (ADD, SUB, AND, OR, SLT, MUL)
    parameter RM_ALU = 3'b001; // Register-Immediate ALU operation (ADDI, SUBI, SLTI)
    parameter LOAD   = 3'b010; // Memory Load operation (LW)
    parameter STORE  = 3'b011; // Memory Store operation (SW)
    parameter BRANCH = 3'b100; // Conditional Branch operation (BEQZ, BNEQZ)
    parameter HALT   = 3'b101; // Halt operation (HLT)

    reg HALTED;       // Set to 1 once HLT reaches WB stage; freezes the pipeline
    reg TAKEN_BRANCH; // Set to 1 when a branch is taken; suppresses writes from flushed instructions

    // ------------------------------------------------
    // STAGE 1: INSTRUCTION FETCH (IF) - triggered on clk1
    // ------------------------------------------------
    always @(posedge clk1)
        if (HALTED == 0)
            begin
                // Check if the branch instruction currently in EX/MEM is taken
                if (((EX_MEM_IR[31:26] == BEQZ)  && (EX_MEM_cond == 1)) ||
                    ((EX_MEM_IR[31:26] == BNEQZ) && (EX_MEM_cond == 0)))
                    begin
                        IF_ID_IR     <= #2 Mem[EX_MEM_ALUOut];   // Fetch instruction from branch target address
                        TAKEN_BRANCH <= #2 1'b1;                 // Mark branch as taken to squash wrong-path writes
                        IF_ID_NPC    <= #2 EX_MEM_ALUOut + 1;    // Next sequential PC after branch target
                        PC           <= #2 EX_MEM_ALUOut + 1;    // Update PC to branch target + 1
                    end
                else
                    begin
                        IF_ID_IR     <= #2 Mem[PC];              // Normal sequential fetch from Mem[PC]
                        IF_ID_NPC    <= #2 PC + 1;               // Save next PC for branch target calculation
                        PC           <= PC + 1;                  // Advance PC to next instruction
                    end
            end

    // ------------------------------------------------
    // STAGE 2: INSTRUCTION DECODE (ID) - triggered on clk2
    // ------------------------------------------------
    always @(posedge clk2)
        if (HALTED == 0)
            begin
                // Read source register rs (bits 25:21); hardwire R0 (5'b00000) to constant 0
                if (IF_ID_IR[25:21] == 5'b00000) ID_EX_A <= 0;
                else ID_EX_A <= #2 Reg[IF_ID_IR[25:21]]; // rs

                // Read source register rt (bits 20:16); hardwire R0 (5'b00000) to constant 0
                if (IF_ID_IR[20:16] == 5'b00000) ID_EX_B <= 0;
                else ID_EX_B <= #2 Reg[IF_ID_IR[20:16]]; // rt

                // Forward NPC and IR to the EX stage
                ID_EX_NPC <= #2 IF_ID_NPC;
                ID_EX_IR  <= #2 IF_ID_IR;

                // Sign-extend the 16-bit immediate field (bits 15:0) to 32 bits
                ID_EX_Imm <= #2 {{16{IF_ID_IR[15]}}, {IF_ID_IR[15:0]}};

                // Decode opcode (bits 31:26) into an instruction category for downstream stages
                case (IF_ID_IR[31:26])
                    ADD, SUB, AND, OR, SLT, MUL : ID_EX_type <= #2 RR_ALU;
                    ADDI, SUBI, SLTI            : ID_EX_type <= #2 RM_ALU;
                    LW                          : ID_EX_type <= #2 LOAD;
                    SW                          : ID_EX_type <= #2 STORE;
                    BEQZ, BNEQZ                 : ID_EX_type <= #2 BRANCH;
                    HLT                         : ID_EX_type <= #2 HALT;
                    default                     : ID_EX_type <= #2 HALT; // Treat unknown opcodes safely as HALT
                endcase
            end

    // ------------------------------------------------
    // STAGE 3: EXECUTE (EX) - triggered on clk1
    // ------------------------------------------------
    always @(posedge clk1)
        if (HALTED == 0)
            begin
                EX_MEM_type  <= #2 ID_EX_type; // Forward instruction type to MEM stage
                EX_MEM_IR    <= #2 ID_EX_IR;   // Forward instruction word to MEM stage
                TAKEN_BRANCH <= #2 0;          // Reset branch-taken flag for the new cycle

                case (ID_EX_type)
                    // Register-Register ALU operations (rs op rt)
                    RR_ALU: begin
                        case (ID_EX_IR[31:26]) // OPCODE
                            ADD     : EX_MEM_ALUOut <= #2 ID_EX_A + ID_EX_B;
                            SUB     : EX_MEM_ALUOut <= #2 ID_EX_A - ID_EX_B;
                            AND     : EX_MEM_ALUOut <= #2 ID_EX_A & ID_EX_B;
                            OR      : EX_MEM_ALUOut <= #2 ID_EX_A | ID_EX_B;
                            SLT     : EX_MEM_ALUOut <= #2 ID_EX_A < ID_EX_B;
                            MUL     : EX_MEM_ALUOut <= #2 ID_EX_A * ID_EX_B;
                            default : EX_MEM_ALUOut <= #2 32'hxxxxxxxx;
                        endcase
                    end

                    // Register-Immediate ALU operations (rs op Imm)
                    RM_ALU: begin
                        case (ID_EX_IR[31:26]) // OPCODE
                            ADDI    : EX_MEM_ALUOut <= #2 ID_EX_A + ID_EX_Imm;
                            SUBI    : EX_MEM_ALUOut <= #2 ID_EX_A - ID_EX_Imm;
                            SLTI    : EX_MEM_ALUOut <= #2 ID_EX_A < ID_EX_Imm;
                            default : EX_MEM_ALUOut <= #2 32'hxxxxxxxx;
                        endcase
                    end

                    // Memory address calculation: Effective Address = R[rs] + Imm
                    LOAD, STORE: begin
                        EX_MEM_ALUOut <= #2 ID_EX_A + ID_EX_Imm; // Effective memory address
                        EX_MEM_B      <= #2 ID_EX_B;             // Pass rt value forward for SW
                    end

                    // Branch target address and zero-comparison evaluation
                    BRANCH: begin
                        EX_MEM_ALUOut <= #2 ID_EX_NPC + ID_EX_Imm; // Branch target address
                        EX_MEM_cond   <= #2 (ID_EX_A == 0);        // 1 if R[rs] == 0, else 0
                    end
                endcase
            end

    // ------------------------------------------------
    // STAGE 4: MEMORY ACCESS (MEM) - triggered on clk2
    // ------------------------------------------------
    always @(posedge clk2)
        if (HALTED == 0)
            begin
                MEM_WB_type <= #2 EX_MEM_type; // Forward instruction type to WB stage
                MEM_WB_IR   <= #2 EX_MEM_IR;   // Forward instruction word to WB stage

                case (EX_MEM_type)
                    RR_ALU, RM_ALU:
                        MEM_WB_ALUOut <= #2 EX_MEM_ALUOut;       // Bypass memory; pass ALU result to WB
                    LOAD:
                        MEM_WB_LMD    <= #2 Mem[EX_MEM_ALUOut];  // Read word from memory at effective address
                    STORE:
                        if (TAKEN_BRANCH == 0)                   // Disable memory write if a branch was taken
                            Mem[EX_MEM_ALUOut] <= #2 EX_MEM_B;   // Write R[rt] to memory at effective address
                endcase
            end

    // ------------------------------------------------
    // STAGE 5: WRITE BACK (WB) - triggered on clk1
    // ------------------------------------------------
    always @(posedge clk1)
        begin
            // Disable register writes and halt if a branch was taken (wrong-path instruction)
            if (TAKEN_BRANCH == 0)
                case (MEM_WB_type)
                    RR_ALU : Reg[MEM_WB_IR[15:11]] <= #2 MEM_WB_ALUOut; // Write ALU result to rd (bits 15:11)
                    RM_ALU : Reg[MEM_WB_IR[20:16]] <= #2 MEM_WB_ALUOut; // Write ALU result to rt (bits 20:16)
                    LOAD   : Reg[MEM_WB_IR[20:16]] <= #2 MEM_WB_LMD;    // Write loaded memory word to rt (bits 20:16)
                    HALT   : HALTED                <= #2 1'b1;          // Halt the processor
                endcase
        end
endmodule


                         
