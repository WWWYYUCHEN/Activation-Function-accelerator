`timescale 1ns/1ps
module dual_div #(
    parameter C_FRAC_MUL  = 16,
    parameter C_sign_in   = 1,
    parameter C_EXP_in    = 8,   // Don't change it
    parameter C_FRAC_in   = 10,
    parameter C_sign_out  = 1,
    parameter C_EXP_out   = 8,   // Don't change it
    parameter C_FRAC_out  = 7
)(
    input  logic clk,
   // input  logic rst,
    input  logic mul_use,
    input  logic [C_sign_in+C_EXP_in+C_FRAC_MUL-1:0] bf16_in_a,
    input  logic [C_sign_in+C_EXP_in+C_FRAC_MUL-1:0] bf16_in_b,
    input  logic [C_sign_in+C_EXP_in+C_FRAC_MUL-1:0] bf16_in_a1,
    output logic [C_sign_in+C_EXP_in+C_FRAC_MUL-1:0] mul_result_out,
    output logic [C_sign_out+C_EXP_out+C_FRAC_out-1:0] bf16_out,
    output logic [C_sign_out+C_EXP_out+C_FRAC_out-1:0] bf16_out1
);
    logic [C_FRAC_MUL-1:0] lookup_table_frac_a,lookup_table_frac_b;
    logic [C_FRAC_in-1:0] Frac_b_shift_buffer; 
    //=========================================================================
    // 例化第一个 div_bf16 模块 (通道 A)
    //=========================================================================
    div_bf16 #(
        .C_FRAC_MUL (C_FRAC_MUL),
        .C_sign_in  (C_sign_in),
        .C_EXP_in   (C_EXP_in),
        .C_FRAC_in  (C_FRAC_in),
        .C_sign_out (C_sign_out),
        .C_EXP_out  (C_EXP_out),
        .C_FRAC_out (C_FRAC_out)
    ) u_div_bf16_a (
        .clk                  (clk),
        .mul_use              (mul_use),
        .bf16_in_a            (bf16_in_a),
        .bf16_in_b            (bf16_in_b),
        .Frac_b_shift_buffer  (Frac_b_shift_buffer),
        .lookup_table_frac    (lookup_table_frac_a),
        .mul_result_out       (mul_result_out),
        .bf16_out             (bf16_out)
    );

    div_bf16_b #(
        .C_FRAC_MUL (C_FRAC_MUL),
        .C_sign_in  (C_sign_in),
        .C_sign_out (C_sign_out),
        .C_EXP_out  (C_EXP_out),
        .C_FRAC_out (C_FRAC_out)
    ) u_div_bf16_b (
        .clk                  (clk),
        .bf16_in_a            (bf16_in_a1),
        .bf16_in_b            (bf16_in_b),
        .lookup_table_frac    (lookup_table_frac_a),
        .bf16_out             (bf16_out1)
    );

RAM_div1  #(
    .data_width(C_FRAC_MUL),
    .addr_width(C_FRAC_in)
)RAM_div1
(
    .clk(clk),
    .addr_a(Frac_b_shift_buffer),
    .dout_a(lookup_table_frac_a)
);

endmodule
