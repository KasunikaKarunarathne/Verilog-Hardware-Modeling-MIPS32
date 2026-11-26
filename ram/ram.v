// ----------------------------------------------------
// FILE NAME: ram.v
// TYPE: module
// DEPARTMENT: Computer Science and Engineering
// AUTHOR: Student
// ----------------------------------------------------
// Release history
// VERSION DATE AUTHOR DESCRIPTION
// 1.0 06/11/2026 Student Initial 1024x8 RAM module
// ----------------------------------------------------
// KEYWORDS: RAM, memory, asynchronous read
// ----------------------------------------------------
// PURPOSE: 1024-word by 8-bit RAM with chip select and write enable
// ----------------------------------------------------

module ram_3 (data_out, data_in, addr, wr, cs);
    parameter addr_size = 10, word_size = 8, memory_size = 1024; 
    input [addr_size-1:0] addr;
    input [word_size-1:0] data_in;
    input wr, cs;
    output [word_size-1:0] data_out;
    reg [word_size-1:0] mem [memory_size-1:0];

    // Asynchronous read
    assign data_out = mem[addr];

    // Synchronous/level-sensitive write
    always @(cs or wr)
        if (cs && wr) mem[addr] = data_in;
endmodule
