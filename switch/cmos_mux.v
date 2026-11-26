module mux4to1 (i0,i1,i2,i3,s0,s1,out);
    input i0,i1,i2,i3,s0,s1;
    output out;
    wire t0,t1,t2,t3;

    tranif0 (i0,t0,s0); tranif0 (t0,out,s1); // data input , data output , control signal 
    tranif1 (i1,t1,s0); tranif0 (t1,out,s1);
    tranif0 (i2,t2,s0); tranif1 (t2,out,s1);
    tranif1 (i3,t3,s0); tranif1 (t3,out,s1);
endmodule
