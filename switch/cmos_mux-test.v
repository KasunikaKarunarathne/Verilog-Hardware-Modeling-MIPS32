module mux4to1_test;
    reg i0,i1,i2,i3,s0,s1;
    wire out; 
    integer k;
    mux4to1 mux_ (i0,i1,i2,i3,s0,s1,out);
    initial 
        begin
            for (k=0;k<64;k=k+1)
                begin
                    #5 {i0,i1,i2,i3,s0,s1} =k;
                    $display ("sel: %2b In: %4b , out: %b ",{s0,s1}, 
                    {i0,i1,i2,i3} ,out);
                end
        end
endmodule