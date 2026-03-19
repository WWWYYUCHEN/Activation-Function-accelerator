`timescale 1ns/1ps
module fpu_result_assembler#(
parameter C_SIGN = 1, 
parameter C_EXP = 8,
parameter C_MANT = 7
)(
    input logic clk,
    input sign_result,//7
    input [C_EXP:0] exp_result,///7
    input [C_MANT-1:0] mantissa_result,///7
    input logic underflow,overflow,///7
    input is_special_case,//7
    input [C_SIGN+C_EXP+C_MANT-1:0] special_result,//7
    output logic [C_SIGN+C_EXP+C_MANT-1:0] result
);   
logic sign_result_buffer;                            
logic [C_EXP:0] exp_result_buffer;                      
logic [C_MANT-1:0] mantissa_result_buffer;              
logic underflow_buffer,overflow_buffer;                 
logic is_special_case_buffer;                           
logic [C_SIGN+C_EXP+C_MANT-1:0] special_result_buffer;  

   always_ff@(posedge clk) begin
   sign_result_buffer <= sign_result;///8
   exp_result_buffer <= exp_result;///8
   mantissa_result_buffer <= mantissa_result;///8
   underflow_buffer <= underflow;///8
   overflow_buffer <= overflow;//8
   is_special_case_buffer <= is_special_case;
   special_result_buffer <= special_result;
   end
           /*                             
    always_comb begin
    if(is_special_case) 
    result = special_result;
    else if(underflow) 
    result = {sign_result,{(C_EXP+C_MANT){1'b0}}};
    else if(overflow)
    result = {sign_result,{C_EXP{1'b1}},{(C_MANT){1'b0}}};
    else 
    result = {sign_result, exp_result[C_EXP-1:0],mantissa_result};
    end    */
     always_comb begin
    if(is_special_case_buffer) 
    result = special_result_buffer;
    else if(underflow_buffer) 
    result = {sign_result_buffer,{(C_EXP+C_MANT){1'b0}}};
    else if(overflow_buffer)
    result = {sign_result_buffer,{C_EXP{1'b1}},{(C_MANT){1'b0}}};
    else 
    result = {sign_result_buffer, exp_result_buffer[C_EXP-1:0],mantissa_result_buffer};
    end  
    
    
endmodule