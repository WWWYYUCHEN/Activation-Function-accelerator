`timescale 1ns/1ps
(*use_dsp = "no"*)
module mantissa_adder #(
C_sign = 1,
C_EXP = 8,
C_FRAC = 7
)(
    input logic clk,
    input logic [(C_FRAC + C_FRAC + 2 )- 1:0] larger_mantissa,
    input logic [(C_FRAC + C_FRAC + 2 )- 1:0] aligned_smaller_mantissa,
    input logic larger_sign,
    input logic smaller_sign,
    output logic [$clog2(C_FRAC + 2)-1:0] leading_zeros,
   // output 
    output logic [(C_FRAC + C_FRAC + 2 ):0] mantissa_result
);
    logic operation_sub;
    logic [$clog2(C_FRAC + 2)-1:0] leading_zeros_pre;
    logic [(C_FRAC + C_FRAC + 2 )- 1:0] larger_mantissa_buffer;                                    
    logic [(C_FRAC + C_FRAC + 2 )- 1:0] aligned_smaller_mantissa_buffer;                            
    logic operation_sub_buffer;
    logic  [(C_FRAC + C_FRAC + 2 ):0] mantissa_result_pre;
    logic [(C_FRAC + C_FRAC + 2 ):0] mantissa_sum,mantissa_diff;
    logic operation_sub_pre;
    always_ff@(posedge clk) begin
   // larger_sign_buffer <= larger_sign;
  //  smaller_sign_buffer <= smaller_sign;
    larger_mantissa_buffer <= larger_mantissa;
    aligned_smaller_mantissa_buffer <= aligned_smaller_mantissa;
    end
    assign mantissa_sum= larger_mantissa_buffer + aligned_smaller_mantissa_buffer;
    assign mantissa_diff = larger_mantissa_buffer - aligned_smaller_mantissa_buffer;
    assign mantissa_result_pre = operation_sub_buffer ? mantissa_diff : mantissa_sum;
    assign operation_sub_pre = larger_sign ^ smaller_sign;
    always_ff@(posedge clk)begin
    operation_sub <= operation_sub_pre;
    operation_sub_buffer <= operation_sub;
    mantissa_result <= mantissa_result_pre;
    leading_zeros <= leading_zeros_pre;////3
    end 
    
      lzc #(
  .WIDTH((C_FRAC+2)),
  .MODE(1),
  .CNT_WIDTH($clog2(C_FRAC + 2))
) lzc (
    .in_i(mantissa_result_pre[(C_FRAC+C_FRAC+2)-:(C_FRAC+2)]),//(mantissa_result[16:8]),
    .cnt_o(leading_zeros_pre)
    );
    
endmodule