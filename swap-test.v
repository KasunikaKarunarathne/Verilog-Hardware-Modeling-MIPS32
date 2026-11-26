module swaptest;
    wire [31:0] a,b,c,d;
    reg clk;
    nonblocking_assign DUT(a,b,c,d,clk);
    initial begin   
        clk =0;
        forever #5 clk =~clk;
    end
    initial begin
        $monitor ($time, " a=%4d, b%4d, c=%4d, d=%4d",a,b,c,d);
        #100 $finish;
    end
endmodule