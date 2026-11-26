// ----------------------------------------------------
// FILE NAME: reg_bank.v
// TYPE: module
// DEPARTMENT: Computer Science and Engineering
// AUTHOR: Student
// ----------------------------------------------------
// Release history
// VERSION DATE AUTHOR DESCRIPTION
// 1.0 07/11/2026 Student 32x32 Register File with Synchronous Reset
// ----------------------------------------------------
// KEYWORDS: register file, dual-port read, synchronous write
// ----------------------------------------------------
// PURPOSE: 32 registers of 32-bit width with dual read ports and one write port
// ----------------------------------------------------

module reg_bank (rdData1, rdData2, wrData, sr1, sr2, wr, dr, reset, clk);
    input clk, reset, wr;
    input [4:0] sr1, sr2, dr; // source 1, source 2, and destination register addresses
    output [31:0] rdData1, rdData2;
    input [31:0] wrData;
    integer k;

    reg [31:0] reg_file [31:0]; // 32x32 register file

    // Continuous read for dual read ports
    assign rdData1 = reg_file[sr1];
    assign rdData2 = reg_file[sr2];

    // Synchronous write and reset
    always @(posedge clk)
        begin
            if (reset)
                begin
                    for (k = 0; k < 32; k = k + 1)
                        reg_file[k] <= 0; // reset all registers
                end
            else if (wr)
                begin
                    reg_file[dr] <= wrData; // write data to destination register
                end
        end
endmodule
