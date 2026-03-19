`timescale 1ns/1ps
module fpu_input_processing#(
parameter C_SIGN = 1, 
parameter C_EXP = 8,
parameter C_MANT = 7
)(
    input logic clk,
    input [C_EXP+C_MANT+C_SIGN-1:0] a, b,
    output sign_a, sign_b,
    output logic [C_EXP-1:0] exp_a, exp_b,
    output logic [C_MANT:0] mantissa_a, mantissa_b,
    output logic a_is_zero, b_is_zero,
    output logic a_is_inf, b_is_inf,
    output logic a_is_nan, b_is_nan,
    output logic a_not_normal_buffer, b_not_normal_buffer 
);

    logic a_not_normal,b_not_normal;
    
    always_ff@(posedge clk) begin
    a_not_normal_buffer <= a_not_normal;
    b_not_normal_buffer <= b_not_normal;
    end
    assign sign_a = a[C_EXP+C_MANT+C_SIGN-1];
    assign sign_b = b[C_EXP+C_MANT+C_SIGN-1];
    assign a_not_normal = (exp_a == 8'd0) ;//&& (|(a[C_MANT-1:0])); //== 7'd0);
    assign b_not_normal = (exp_b == 8'd0);// && (|(b[C_MANT-1:0]));// == 7'd0);
    assign a_is_zero = (exp_a == 8'd0) && (a[C_MANT-1:0] == 'd0);
    assign b_is_zero = (exp_b == 8'd0) && (b[C_MANT-1:0] == 'd0);
    assign a_is_inf = (exp_a == 8'hFF) && (a[C_MANT-1:0] == 'd0);
    assign b_is_inf = (exp_b == 8'hFF) && (b[C_MANT-1:0] == 'd0);
    assign a_is_nan = (exp_a == 8'hFF) && (a[C_MANT-1:0] != 'd0);
    assign b_is_nan = (exp_b == 8'hFF) && (b[C_MANT-1:0] != 'd0);
    assign mantissa_a = a_not_normal ? {1'b0, a[C_MANT-1:0]}:{1'b1, a[C_MANT-1:0]};
    assign mantissa_b = b_not_normal ? {1'b0, b[C_MANT-1:0]}:{1'b1, b[C_MANT-1:0]};
    assign exp_a = a[(C_EXP+C_MANT+C_SIGN-2)-:C_EXP];
    assign exp_b = b[(C_EXP+C_MANT+C_SIGN-2)-:C_EXP];
    
endmodule