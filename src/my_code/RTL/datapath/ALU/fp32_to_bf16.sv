`timescale 1ns/1ps
module fp32_to_bf16 (
    input  logic [31:0] fp32,
    output logic [15:0] bf16
);

    logic        sign;
    logic [7:0]  exp;
    logic [6:0]  mant;
    logic [14:0] exp_mant;
    logic        round_up;

    assign sign     = fp32[31];
    assign exp      = fp32[30:23];
    assign mant     = fp32[22:16];
    assign round_up = (fp32[15] && (|fp32[14:0] || fp32[16]))&&(exp != 8'hFF);
    assign exp_mant = {exp, mant} + round_up;

    assign bf16 ={sign, exp_mant};

endmodule