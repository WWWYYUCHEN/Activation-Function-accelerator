`timescale 1ns/1ps
module input_decoder #(
C_sign = 1,
C_EXP = 8,
C_FRAC = 7
)(
    input [C_sign + C_EXP + C_FRAC - 1:0] in,
    output sign,
    output [C_EXP-1:0] exp,
    output [C_FRAC-1:0] frac,
   // output is_zero,
    output is_inf,
    output normal,
    output is_nan
);

    assign sign = in[C_sign + C_EXP + C_FRAC - 1];
    assign exp = in[C_EXP+C_FRAC-1:C_FRAC];
    assign frac = in[C_FRAC-1:0];
    
    //assign is_zero = (exp == 'b0) && (frac == 'b0);
    assign is_inf = (exp == {C_EXP{1'b1}}) && (~|frac);
    assign is_nan = (exp == {C_EXP{1'b1}}) && (|frac);

    assign normal = ~((exp == {C_EXP{1'b0}}));
endmodule