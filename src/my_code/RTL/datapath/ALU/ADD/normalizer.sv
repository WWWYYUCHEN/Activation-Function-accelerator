`timescale 1ns/1ps
module normalizer #(
C_sign = 1,
C_EXP = 8,
C_FRAC = 7
)(
    input logic clk,
    input logic [(C_FRAC+C_FRAC+2):0] mantissa_result,
    input logic [C_EXP-1:0] original_exp,
    input logic a_b_unnormal,
    input logic [$clog2(C_FRAC + 2)-1:0] leading_zeros,
    output logic [C_FRAC:0] normalized_mantissa,
    output logic shift,
    (*use_dsp = "no"*)
    output logic [C_EXP-1:0] normalized_exp
); 
    logic [$clog2(C_FRAC + 2)-1:0] left_shift;
    logic unnormal_to_normal,unnormal_to_normal_buffer;
    logic [(C_FRAC+C_FRAC+2):0]mantissa_result_buffer;
    logic [$clog2(C_FRAC + 2)-1:0] exp_shift,exp_shift_buffer;
    logic [(C_FRAC+C_FRAC+2):0] normalized_mantissa_buffer,normalized_mantissa_middle,normalized_mantissa_middle_pre;
    logic [C_EXP-1:0] normalized_exp_pre,normalized_exp_buffer,normalized_exp_middle_pre,original_exp_add,original_exp_add_buffer;
    (*use_dsp = "yes"*)
     logic [C_EXP-1:0] original_exp_add_pre;
    logic [C_EXP-1:0] normalized_exp_middle;//,original_exp_add_pre;
    logic unnormal,unnormal_buffer,unnormal_mantissa,unnormal_mantissa_buffer,unnormal_mantissa_pre;

    assign left_shift = exp_shift_buffer  - unnormal_buffer + unnormal_mantissa_buffer;
    assign original_exp_add_pre = original_exp + 1'b1;
    assign unnormal_mantissa_pre =  (~|(original_exp));
    always_ff@(posedge clk) begin
    original_exp_add <=  original_exp_add_pre;
    original_exp_add_buffer <= original_exp_add;
    unnormal_mantissa <= unnormal_mantissa_pre;
    exp_shift_buffer <= exp_shift;
    unnormal_buffer <= unnormal;
    unnormal_mantissa_buffer <= unnormal_mantissa;///2
    //unnormal_to_normal_buffer <= unnormal_to_normal;
    end
    
    always_ff@(posedge clk) begin
    mantissa_result_buffer <= mantissa_result;
    
   // normalized_mantissa_middle <= normalized_mantissa_middle_pre;//////2
    //normalized_exp_middle <= normalized_exp_middle_pre;
  //  normalized_exp_pre <= normalized_exp_middle;
    normalized_exp_buffer <= normalized_exp_middle;//normalized_exp_pre;
    normalized_mantissa_buffer <= normalized_mantissa_middle_pre;//normalized_mantissa_middle;/////3
    end
    assign normalized_mantissa_middle_pre = mantissa_result_buffer << left_shift;// (exp_shift_buffer  - unnormal_buffer + unnormal_mantissa_buffer);
    //assign normalized_exp_middle_pre = original_exp_add - exp_shift;//original_exp + 5'd1 - exp_shift;
    assign normalized_exp_middle = original_exp_add_buffer - exp_shift_buffer + unnormal_to_normal_buffer;//original_exp + 5'd1 - exp_shift;
  
    assign normalized_exp =normalized_exp_buffer + ( normalized_mantissa_buffer[(C_FRAC+C_FRAC+1):C_FRAC+1] == {(C_FRAC+1){1'b1}});//(leading_zeros==5'd16)?8'd0:(original_exp + 5'd1 - exp_shift + (normalized_mantissa_middle[14:7] == 8'b11111111));
    
    assign unnormal_to_normal_buffer =  unnormal_buffer && mantissa_result_buffer[(C_FRAC+C_FRAC+1)];
    
    always_comb begin
    //exp_shift = 0;
    //unnormal = 0;
    if((original_exp_add > leading_zeros) ) begin
    exp_shift = leading_zeros;
    unnormal = 0;
    end else begin // if((original_exp_add <= leading_zeros))begin
    exp_shift = original_exp_add;
    unnormal = 1;
    end end
    assign shift = ((|normalized_mantissa_buffer[C_FRAC:0])&&normalized_mantissa_buffer[C_FRAC+1])||(normalized_mantissa_buffer[C_FRAC+2:C_FRAC+1] == 2'b11);
    assign normalized_mantissa = normalized_mantissa_buffer[(C_FRAC+C_FRAC+2)-:(C_FRAC+1)] + shift;
endmodule