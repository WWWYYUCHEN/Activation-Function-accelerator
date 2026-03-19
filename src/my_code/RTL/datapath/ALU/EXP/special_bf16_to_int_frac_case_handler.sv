`timescale 1ns/1ps
module special_bf_to_int_frac_case_handler#(
parameter C_SIGN = 1, 
parameter C_EXP = 8,
parameter C_MANT = 17
)(
input logic sign,
input logic [C_EXP-1:0] E,
input logic is_NAN,is_INF,
output logic special);

//logic sp;
always_comb begin
special = is_NAN||is_INF||(E <= 117 );
end
endmodule
