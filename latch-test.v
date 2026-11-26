module latchtest;
    reg S,R;
    wire Q,Q_bar;
    sr_latch LAT(Q,Q_bar,S,R);
    initial 
        begin
            $monitor ($time, " S=%b, R=%b, Q=%b, Q_bar=%b",S,R,Q,Q_bar);
            S= 1'b0; R=1'b1;
            #5 S= 1'b1; R=1'b1;
            #5 S= 1'b1; R=1'b0;
            #5 S= 1'b1; R=1'b1;
            #5 S= 1'b0; R=1'b0;
            #5 S= 1'b1; R=1'b1;
        end
endmodule