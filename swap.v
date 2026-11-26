module nonblocking_assign(
    output integer a,b,c,d,
    input clk
    );
    initial begin
        a =30; b=20; c =15; d=5;
    end
    always @(posedge clk)
        begin
            a <= b+c;
            d <= a-3;
            b <= d+10;
            c <= c+1;
        end
endmodule 