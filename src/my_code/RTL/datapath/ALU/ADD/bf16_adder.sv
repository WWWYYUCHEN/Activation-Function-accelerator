`timescale 1ns/1ps
//(*use_dsp = "yes"*)
module bf16_adder #(
C_sign = 1,
C_EXP = 8,
C_FRAC = 10
)(
    input logic clk,
    (*MAX_FANOUT=10*)input logic [C_sign + C_EXP + C_FRAC - 1:0] a,
    (*MAX_FANOUT=10*)input logic [C_sign + C_EXP + C_FRAC - 1:0] b,
    output [C_sign + C_EXP + C_FRAC - 1:0] out
    //output logic compare_result//compare_result  1:b big   0:a big
);
    logic [C_sign + C_EXP + C_FRAC - 1:0] a_buffer;
    logic [C_sign + C_EXP + C_FRAC - 1:0] b_buffer;
    logic invalid;
    logic a_normal,b_normal,a_normal_buffer,b_normal_buffer;
    logic a_sign, b_sign,a_sign_buffer, b_sign_buffer;
    logic [C_EXP-1:0] a_exp,a_exp_buffer, b_exp,b_exp_buffer;
    logic [C_FRAC-1:0] a_frac, b_frac;
    logic /*a_zero, b_zero,*/ a_inf, b_inf, a_nan, b_nan;
    
    (*MAX_FANOUT=20*) logic exp_agtb,a_b_unnormal,a_b_unnormal1;
    logic exp_agtb_buffer;
    logic [$clog2(C_FRAC+2)-1:0] exp_diff;
    logic [C_EXP-1:0] larger_exp,larger_exp_buffer;
    wire larger_sign;
    wire [C_FRAC:0] larger_mantissa, smaller_mantissa;
    
    wire [(C_FRAC + C_FRAC + 2 )- 1:0] aligned_smaller_mantissa;
   // wire operation_sub;
    wire [(C_FRAC + C_FRAC + 2 ):0] mantissa_result;
    
    wire [$clog2(C_FRAC+2)-1:0] leading_zeros;
    wire [C_FRAC:0] normalized_mantissa;
    wire [C_EXP-1:0] normalized_exp;  
    logic shift; 
    logic equal;
    logic big_diff;
    logic larger_data;
    always_ff@(posedge clk) begin
    //exp_agtb_buffer <= exp_agtb;
    a_exp_buffer <= ((a_exp - b_exp)>=(C_FRAC+2));//a_exp;
    b_exp_buffer <= ((b_exp - a_exp)>=(C_FRAC+2)); //b_exp;
    end
    assign big_diff = (exp_agtb_buffer&&a_exp_buffer)||((~exp_agtb_buffer)&&b_exp_buffer);
    always_ff@(posedge clk) begin
    a_buffer <= a;
    b_buffer <= b;
    larger_exp_buffer <= larger_exp;
    a_normal_buffer <= a_normal;
    b_normal_buffer <= b_normal;
    //a_b_unnormal <=(~(a_normal||b_normal));
    a_b_unnormal1 <= (~(a_normal_buffer||b_normal_buffer));
    a_sign_buffer <= a_sign;
    b_sign_buffer <= b_sign;
    end //end
    
   /* always_comb begin
    if(a_sign^b_sign) begin
    compare_result = a_sign;
    end else if(a_sign)begin
    compare_result = larger_data;
    end else begin
    compare_result = ~larger_data;
    end end
    */
    input_decoder#(
.C_sign(C_sign),
.C_EXP(C_EXP),
.C_FRAC(C_FRAC)
)decoder_a (
        .in(a),
        .sign(a_sign),
        .exp(a_exp),
        .frac(a_frac),
        //.is_zero(a_zero),
        .is_inf(a_inf),
        .normal(a_normal),
        .is_nan(a_nan)
    );
    
    input_decoder #(
.C_sign(C_sign),
.C_EXP(C_EXP),
.C_FRAC(C_FRAC)
) decoder_b (
        .in(b),
        .sign(b_sign),
        .exp(b_exp),
        .frac(b_frac),
        //.is_zero(b_zero),
        .is_inf(b_inf),
        .normal(b_normal),
        .is_nan(b_nan)
    );
    
    exponent_comparator #(
.C_sign(C_sign),
.C_EXP(C_EXP),
.C_FRAC(C_FRAC)
)exp_comp (
        .clk(clk),
        .a_exp(a_exp),
        .b_exp(b_exp),
        .a_normal(a_normal),
        .b_normal(b_normal),
        .equal(equal),
        .exp_agtb_buffer(exp_agtb_buffer),
        .exp_agtb(exp_agtb),
        .exp_diff(exp_diff),
        .larger_exp(larger_exp)
    );
    
    mantissa_selector #(
.C_sign(C_sign),
.C_EXP(C_EXP),
.C_FRAC(C_FRAC)
)mant_sel (
        .clk(clk),
        .a_sign(a_sign),
        .b_sign(b_sign),
        .equal(equal),
        .a_mantissa({a_normal, a_frac}),
        .b_mantissa({b_normal, b_frac}),
        .larger_data(larger_data),
        .exp_agtb(exp_agtb),
        .larger_sign(larger_sign),
        .larger_mantissa(larger_mantissa),
        .smaller_mantissa(smaller_mantissa)
    );
    
    mantissa_aligner #(
.C_sign(C_sign),
.C_EXP(C_EXP),
.C_FRAC(C_FRAC)
)aligner (
        .clk(clk),
        .smaller_mantissa(smaller_mantissa),
        .big_diff(big_diff),
        .exp_diff(exp_diff),
        .aligned_mantissa(aligned_smaller_mantissa)
    );
    
    mantissa_adder #(
.C_sign(C_sign),
.C_EXP(C_EXP),
.C_FRAC(C_FRAC)
)m_adder (
        .clk(clk), 
        .larger_mantissa({larger_mantissa,{(C_FRAC + 1){1'b0}}}),
        .aligned_smaller_mantissa(aligned_smaller_mantissa),
        .larger_sign(a_sign),
        .smaller_sign(b_sign),
        .leading_zeros(leading_zeros),
        //.operation_sub(operation_sub),
        .mantissa_result(mantissa_result)
    );
    
    normalizer #(
.C_sign(C_sign),
.C_EXP(C_EXP),
.C_FRAC(C_FRAC)
)norm (
        .clk(clk),
        .mantissa_result(mantissa_result),
        .original_exp(larger_exp_buffer),
        .a_b_unnormal(a_b_unnormal1),
        .leading_zeros(leading_zeros),
        .normalized_mantissa(normalized_mantissa),
        .shift(shift),
        .normalized_exp(normalized_exp)
    );
    special_case_handler_adder #(
.C_sign(C_sign),
.C_EXP(C_EXP),
.C_FRAC(C_FRAC)
)special_handler (
        .clk(clk),
        .a_sign(a_sign),
        .b_sign(b_sign),
        .a_inf(a_inf),
        .b_inf(b_inf),
        .a_nan(a_nan),
        .b_nan(b_nan),
        .shift(shift),
        .larger_sign(larger_sign),
        .normalized_exp(normalized_exp),
        .normalized_mantissa(normalized_mantissa),
        .high_precision_out(out)
    );

endmodule