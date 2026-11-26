module mux16to1 (in , sel,out);
    input [15:0] in;
    input [3:0] sel;
    output out;
    assign out = in[sel];
endmodule

module mux4to1 (in , sel,out);
    input [3:0] in;
    input [1:0] sel;
    output out;
    assign out = in[sel];
endmodule

module mux2to1 (in , sel,out);
    input [1:0] in;
    input sel;
    output out;
    assign out = in[sel];
endmodule


module mux4to1_nested (in , sel,out);
    input [3:0] in;
    input [1:0] sel;
    output out;
    wire [1:0] t;
    mux2to1_gate M0 (in[1:0],sel[0],t[0]);
    mux2to1_gate M1 (in[3:2],sel[0],t[1]);
    mux2to1_gate M2 (t,sel[1],out);
endmodule

module mux2to1_gate (in,sel,out);
    input [1:0] in;
    input sel;
    output out;
    wire t1,t2,t3;

    not G1 (t1,sel);
    and G2 (t2,in[0],t1);
    and G3 (t3,in[1],sel);
    or  G4 (out,t2,t3);
endmodule

module mux16to1_nested (in , sel,out);
    input [15:0] in;
    input [3:0] sel;
    output out;
    wire [3:0] t;
    mux4to1_nested M0 (in[3:0],sel[1:0],t[0]);
    mux4to1_nested M1 (in[7:4],sel[1:0],t[1]);
    mux4to1_nested M2 (in[11:8],sel[1:0],t[2]);
    mux4to1_nested M3 (in[15:12],sel[1:0],t[3]);
    mux4to1_nested M4 (t,sel[3:2],out);

endmodule