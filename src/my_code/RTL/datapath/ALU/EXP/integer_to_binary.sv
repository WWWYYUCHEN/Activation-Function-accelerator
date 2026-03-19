`timescale 1ns/1ps
module integer_to_binary#(
parameter C_SIGN = 1, 
parameter C_EXP = 8,
parameter C_MANT = 17
)(
input logic clk,
//input logic sub_lookup_table,
input logic sub_able,
input logic sign,
input logic [15:0] integer_part,
output logic special_overflow,
(*use_dsp = "yes"*)
output logic [7:0] exp
);
logic [C_EXP-1:0] exp_int_pre,exp_int;
logic sub;    
logic [6:0] FRAC_pre,FRAC;
logic [15:0] exp_shift,exp_shift_pre;
logic [2:0] shift_left;
assign FRAC_pre = integer_part[6:0];
assign exp_int_pre =  integer_part[14:7];   
assign sub  = sub_able&&sign;
assign shift_left = exp_int_pre-126;
assign exp_shift_pre = {8'd0,1'b1,FRAC_pre}<<shift_left;//(exp_int_pre-126);
always_ff@(posedge clk) begin
exp_shift <= exp_shift_pre;
exp_int <= exp_int_pre;
FRAC <= FRAC_pre;
end
always_comb begin
special_overflow = 0;
if(exp_int=={C_EXP{1'b0}}) begin
exp = 8'd127 - sub;
end else if(exp_int<134)begin
exp = sign?(8'd127 - exp_shift[15:8] - sub):(8'd127 + exp_shift[15:8]);
end else if((sign)&&(exp_int==134)&&(FRAC<=6))begin
exp = 8'd127 - {1'b1,FRAC} - sub;
end else begin
special_overflow = 1;
exp = 1;
end end  
endmodule


