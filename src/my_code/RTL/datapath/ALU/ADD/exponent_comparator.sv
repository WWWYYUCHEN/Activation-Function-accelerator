`timescale 1ns/1ps
module exponent_comparator#(
C_sign = 1,
C_EXP = 8,
C_FRAC = 7
)(
    input logic clk,
    input logic [C_EXP-1:0] a_exp,
    input logic [C_EXP-1:0] b_exp,
    input logic a_normal,
    input logic b_normal,
    output logic exp_agtb,exp_agtb_buffer,
    output logic equal,
    output logic [$clog2(C_FRAC+2)-1:0] exp_diff,
    //output 
    output logic [C_EXP-1:0] larger_exp
); 
    logic [C_EXP-1:0] a_exp_buffer;
    logic [C_EXP-1:0] b_exp_buffer;
   // logic exp_agtb_buffer;
    logic normal,normal_buffer;
    logic [$clog2(C_FRAC+2)-1:0] exp_diff_middle,exp_diff_middle_buffer;
    assign normal = a_normal ^ b_normal;//(~(a_normal&&b_normal))&&(|exp_diff_middle);
    assign equal = (a_exp==b_exp);
    assign exp_agtb = (a_exp > b_exp);
    always_comb begin 
     exp_diff_middle = exp_agtb ? (a_exp - b_exp) : (b_exp - a_exp);
     exp_diff = exp_diff_middle_buffer - normal_buffer;  //1
    // larger_exp = exp_agtb ? a_exp : b_exp;
     larger_exp = exp_agtb_buffer ? a_exp_buffer : b_exp_buffer;
     end

    always_ff@(posedge clk) begin
    exp_agtb_buffer <= exp_agtb;
    a_exp_buffer <= a_exp;
    b_exp_buffer <= b_exp;
    exp_diff_middle_buffer <= exp_diff_middle;
    normal_buffer <= normal;
    end
endmodule