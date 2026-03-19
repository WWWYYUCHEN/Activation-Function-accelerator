`timescale 1ns/1ps
module DEC_splitter#(
parameter C_SIGN = 1, 
parameter C_EXP = 8,
parameter lookuptable_width = 11,
parameter C_MANT = 18
)(
input logic sign,
input logic special,
input logic [C_EXP-1:0]E,
input logic [C_MANT-1:0]F,
output logic [C_SIGN+C_EXP+lookuptable_width:0]decimal_part
);
logic [C_EXP-1:0]E_shift;
logic [C_MANT:0] F_in,F_shift;
logic [3:0] shift;
assign F_in = {1'b1,F};
assign shift[2:0] = E[2:0]+2;
assign shift[3] = (shift[2:0]==2'b00); 
assign F_shift = F_in<<shift;
assign E_shift = E - shift;
always_comb begin
decimal_part = 0;
//if(~special) begin 
if(E<=126)  begin
decimal_part = {sign,E,F_in[(C_MANT)-:lookuptable_width+1]};//{sign,E,1'b1,F[(C_MANT)-:lookuptable_width]};
end else  if(E<=134) begin 
decimal_part = {sign,E_shift,F_shift[(C_MANT)-:lookuptable_width+1]};
end end
//end
endmodule