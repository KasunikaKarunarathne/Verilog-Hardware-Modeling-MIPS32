// ----------------------------------------------------
// FILE NAME: reg_bank-test.v
// TYPE: Testbench
// DEPARTMENT: Computer Engineering
// AUTHOR: Student
// ----------------------------------------------------
// Release history
// VERSION DATE AUTHOR DESCRIPTION
// 1.0 07/11/2026 Student Testbench for 32x32 Register File
// ----------------------------------------------------
// KEYWORDS: register file testbench, dual read, write test
// ----------------------------------------------------
// PURPOSE: Verify write, reset, and dual-port read functionality
// ----------------------------------------------------

// ----------------------------------------------------
// FILE NAME: reg_bank-test.v
// TYPE: Testbench
// DEPARTMENT: Computer Science and Engineering
// AUTHOR: Student
// ----------------------------------------------------
// Release history
// VERSION DATE AUTHOR DESCRIPTION
// 1.0 07/11/2026 Student Testbench for 32x32 Register File
// ----------------------------------------------------
// KEYWORDS: register file testbench, dual read, write test
// ----------------------------------------------------
// PURPOSE: Verify write, reset, and dual-port read functionality
// ----------------------------------------------------

module regfile_test;
    reg [4:0] sr1, sr2, dr;
    reg [31:0] wrData;
    wire [31:0] rdData1, rdData2;
    reg write, reset, clk;
    integer k;

    // Instance name changed from 'reg' (reserved keyword) to 'REG'
    reg_bank REG (rdData1, rdData2, wrData, sr1, sr2, write, dr, reset, clk);

    initial clk = 0;
    always #5 clk = ~clk;

    initial 
        begin
            $dumpfile ("regfile.vcd"); 
            $dumpvars (0, regfile_test);
            #1 reset = 1; write = 0;
            #5 reset = 0;
        end

    initial 
        begin
            #7;
            // Write 10*k to register k
            for (k = 0; k < 32; k = k + 1)
                begin
                    dr = k;
                    write = 1;
                    wrData = 10 * k;
                    #10;
                    write = 0;
                end

            #20;
            // Read two registers at a time
            for (k = 0; k < 32; k = k + 2)
                begin
                    sr1 = k;
                    sr2 = k + 1;
                    #2; // Allow continuous assign to propagate before display
                    $display ("reg[%2d] = %4d, reg[%2d] = %4d", sr1, rdData1, sr2, rdData2);
                end
            #200 $finish;
        end
endmodule
