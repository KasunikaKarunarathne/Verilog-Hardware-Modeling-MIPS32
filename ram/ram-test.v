// ----------------------------------------------------
// FILE NAME: ram-test.v
// TYPE: Testbench
// DEPARTMENT: Computer Science and Engineering
// AUTHOR: Student
// ----------------------------------------------------
// Release history
// VERSION DATE AUTHOR DESCRIPTION
// 1.0 06/11/2026 Student Initial testbench for RAM
// ----------------------------------------------------
// KEYWORDS: RAM testbench, memory write, memory read
// ----------------------------------------------------
// PURPOSE: Verify 1024x8 RAM read and write operations
// ----------------------------------------------------

module RAM_test;
    reg [9:0] address;
    wire [7:0] data_out;
    reg [7:0] data_in;
    reg write, select;
    integer k, myseed;

    ram_3 RAM (data_out, data_in, address, write, select);

    initial 
        begin
            // writing to memory
            for (k = 0; k <= 1023; k = k + 1)
                begin   
                    address = k;
                    data_in = (k + k) % 256;
                    write = 1;
                    select = 1;
                    #2 write = 0; select = 0;
                end

            // reading from memory
            repeat (20)
                begin
                    #2 address = $random(myseed) % 1024;
                    write = 0; select = 1;
                    #1; // small delay to allow data_out to update
                    $display ("Address : %5d, Data : %4d", address, data_out);
                end
        end

    initial myseed = 35;
endmodule