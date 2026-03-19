`timescale 1ns / 1ps
module Address_re_explanation(
input logic [10:0] addr_input,
output logic [10:0] addr_output
    );
logic re_explanation,shift;
assign shift = addr_input[8:7] == 2'b11;
assign re_explanation = addr_input[10];
always_comb begin
if(re_explanation) begin
    if(shift) begin
    addr_output[9:0] = addr_input[9:0] - 384;
    end else begin
    addr_output[9:0] = addr_input[9:0];
    end
    addr_output[10] = shift;
 end
else begin
    addr_output[9:0] = addr_input[9:0];
    addr_output[10] = 0;
end 
end
    
endmodule
