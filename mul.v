module MUL_datapath (eqz, lda,ldb,ldp,clrp,decb,data_in,clk);
    input lda,ldb,ldp,clrp,decb,clk;
    input [15:0] data_in;
    output eqz;
    wire [15:0] X,Y,Z,Bout, Bus;
    assign Bus =data_in;

    PIPO1 A (X,Bus,lda,clk);
    PIPO2 P (Y,Z,ldp,clrp,clk);
    CNTR  B (Bout, Bus,ldb,decb,clk);
    ADD AD (Z,X,Y);
    EQZ COMP (eqz,Bout);
endmodule

module PIPO1 (dout,din,ld,clk);
    input [15:0] din;
    input ld,clk;
    output reg [15:0] dout;

    always @(posedge clk)
        if (ld) dout <= din;
endmodule

module PIPO2 (dout ,din, ld,clr,clk);
    input [15:0] din;
    input ld,clr,clk;
    output reg [15:0] dout;
    always @(posedge clk)
        if (clr) dout <= 16'b0;
        else if (ld) dout <= din;
endmodule

module ADD (out,in1, in2);
    input [15:0] in1,in2;
    output reg [15:0] out;

    always @(*)
        out = in1 +in2;
endmodule

module EQZ (eqz,data);
    input [15:0] data;
    output eqz;

    assign eqz = (data == 0);
endmodule

module CNTR (dout ,din,ld,dec,clk);
    input [15:0] din;
    input ld,clk,dec;
    output reg [15:0] dout;
    always @(posedge clk)
        if (ld) dout <=din;
        else if (dec) dout <= dout -1;
endmodule


module controller (lda,ldb,ldp,clrp,decb,done,clk,eqz, start);
    input clk,eqz,start;
    output reg lda,ldb,ldp,clrp,decb,done;
    reg [2:0] state;
    parameter s0=3'b000,s1=3'b001,s2=3'b010,s3=3'b011,s4=3'b100;

    always @(posedge clk)
        begin
            case (state)
                s0: if (start) state <= s1;
                s1: state <=s2;
                s2: state <=s3;
                s3: #2 if (eqz) state <= s4;
                s4: state <= s4;
                default : state <= s0;
            endcase
        end

    always @(state)
        begin
            case (state)
                s0: begin #1 lda =0; ldb=0;ldp =0;clrp=0;decb=0;done =0; end
                s1: begin #1 lda =1; end
                s2: begin #1 lda=0;ldb=1; clrp=1; end
                s3: begin #1 ldb=0;clrp=0;ldp=1;decb =1;end
                s4: begin #1 done=1;ldp=0;decb=0;ldb=0; end
                default: begin #1 lda =0; ldb=0;ldp =0;clrp=0;decb=0;done =0; end
            endcase
        end
endmodule