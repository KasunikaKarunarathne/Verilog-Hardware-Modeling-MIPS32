module parity_gen(clk, x , z);
    input clk,x;
    output reg z; 
    reg even_odd;
    parameter ODD =1 , EVEN =0;
    always @(posedge clk)
        case (even_odd)
            EVEN: begin 
                z <= x ? 1:0;
                even_odd    <= x ? ODD :EVEN;
            end
            ODD : begin
                z <=x ? 0:1;
                even_odd <= x ?EVEN : ODD;
            end
            default : even_odd <= EVEN;
        endcase
endmodule 