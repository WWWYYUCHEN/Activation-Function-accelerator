`timescale 1ns/1ps
module INT_splitter#(
parameter C_SIGN = 1, 
parameter C_EXP = 8,
parameter C_MANT = 17
)(
input logic special,
input logic sign,
input logic [C_EXP-1:0]E,
input logic [C_MANT-1:0]F,
output logic [1+8+7-1:0]integer_part
    );
    logic [2:0] shift;
    logic [6:0] mask;
    assign shift = E[2:0]+1;
    always_comb begin 
  //  integer_part = '0;
 //   if(~special) begin
    if(E>=127) begin
    mask = ~((7'b1111111)>>(shift));
    integer_part[1+8+7-1] = sign;
    integer_part[7+8-1:7] = E;
    integer_part[7-1:0] = (F[(C_MANT-1)-:7] & mask);
    end else begin
    integer_part = {sign,{(8+7){1'd0}}};
    end end// end
endmodule
