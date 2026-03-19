`timescale 1ns/1ps
module fpu_multiplier#(
parameter C_SIGN = 1, 
parameter C_EXP = 8,
parameter C_MANT = 16
)(
    input logic clk,
    input [C_EXP+C_MANT+C_SIGN-1:0] a, b,
    output [C_EXP+C_MANT+C_SIGN-1:0] result
);
    // �ڲ��ź�
    logic [C_EXP+C_MANT+C_SIGN-1:0] a_buffer,b_buffer;
    wire sign_a, sign_b;
    wire [C_EXP-1:0] exp_a, exp_b;
    wire [C_MANT:0] mantissa_a, mantissa_b;
    wire a_is_zero, b_is_zero;
    wire a_is_inf, b_is_inf;
    wire a_is_nan, b_is_nan;
    wire a_not_normal,b_not_normal;
    logic normalizing_shift_next;
    wire sign_result,sign_result_buffer;
    wire [C_EXP:0] exp_result;
    wire overflow, underflow;
    wire [C_MANT-1:0] mantissa_result;
    wire normalizing_shift;
    wire is_special_case;
    wire [C_EXP+C_MANT+C_SIGN-1:0] special_result;
   // logic [2:0] mantissa_shift;
    //logic [2:0] unnormalizing_shift;
    logic [(2*C_MANT+1)+C_EXP:0] mantissa_product;
    logic [(2*C_MANT+1):0] mantissa_product_no;
    logic [$clog2(C_MANT+2)-1:0] mantissa_shift_right_able;
   // logic [2:0] cnt_o;
   // logic [4:0] mantissa_shift_right;
    always_ff@(posedge clk) begin
    a_buffer <= a;
    b_buffer <= b;
    end
    
    fpu_input_processing #(
    .C_SIGN(C_SIGN),  
    .C_EXP(C_EXP),   
    .C_MANT(C_MANT)  
  ) ip (
        .clk(clk),
        .a(a_buffer), .b(b_buffer),
        .sign_a(sign_a), .sign_b(sign_b),
        .exp_a(exp_a), .exp_b(exp_b),
        .mantissa_a(mantissa_a), .mantissa_b(mantissa_b),
        .a_is_zero(a_is_zero), .b_is_zero(b_is_zero),
        .a_is_inf(a_is_inf), .b_is_inf(b_is_inf),
        .a_is_nan(a_is_nan), .b_is_nan(b_is_nan),
        .a_not_normal_buffer(a_not_normal), .b_not_normal_buffer(b_not_normal)
    );
    
    fpu_special_case_handler #(
    .C_SIGN(C_SIGN),  
    .C_EXP(C_EXP),   
    .C_MANT(C_MANT)  
  )sch(
        .clk(clk),
        .a_is_zero(a_is_zero), .b_is_zero(b_is_zero),
        .a_is_inf(a_is_inf), .b_is_inf(b_is_inf),
        .a_is_nan(a_is_nan), .b_is_nan(b_is_nan),
        //.underflow(underflow), .overflow(overflow),
        .special_result(special_result),
        .sign_result(sign_result),
       // .special(special),
        .is_special_case(is_special_case)
    );
    
    fpu_sign_calculator sc(
        .clk(clk),
        .sign_a(sign_a), .sign_b(sign_b),
        .sign_result(sign_result),
        .sign_result_buffer(sign_result_buffer)
    );
    
    fpu_mantissa_calculator #(
    .C_SIGN(C_SIGN),  
    .C_EXP(C_EXP),   
    .C_MANT(C_MANT)  
  )mc(
        .clk(clk),
        .mantissa_a(mantissa_a), .mantissa_b(mantissa_b),
        .mantissa_result(mantissa_result),
        .mantissa_product(mantissa_product),
        .mantissa_product_no_buffer(mantissa_product_no),
        .normalizing_shift_next(normalizing_shift_next),
        .mantissa_shift_right_able(mantissa_shift_right_able),
        .normalizing_shift(normalizing_shift)
    );
    
    fpu_exponent_calculator #(
    .C_SIGN(C_SIGN),  
    .C_EXP(C_EXP),   
    .C_MANT(C_MANT)  
  )ec(
        .clk(clk),
        .exp_a(exp_a), .exp_b(exp_b),
        .normalizing_shift(normalizing_shift),
        .exp_result_real(exp_result),
        .normalizing_shift_next(normalizing_shift_next),
        .a_not_normal(a_not_normal), .b_not_normal(b_not_normal),
        .mantissa_product(mantissa_product),
        .mantissa_product_no(mantissa_product_no),     
        .mantissa_shift_right_able(mantissa_shift_right_able),
        .overflow(overflow), .underflow(underflow)
    );

    
    fpu_result_assembler #(
    .C_SIGN(C_SIGN),  
    .C_EXP(C_EXP),   
    .C_MANT(C_MANT)  
  )ra(
        .clk(clk),
        .sign_result(sign_result_buffer),
        .exp_result(exp_result),
        .mantissa_result(mantissa_result),
        .is_special_case(is_special_case),
        .overflow(overflow), .underflow(underflow),
        .special_result(special_result),
        .result(result)
    );
endmodule