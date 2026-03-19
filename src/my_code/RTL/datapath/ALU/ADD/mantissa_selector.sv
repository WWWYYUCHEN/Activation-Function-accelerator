`timescale 1ns/1ps
module mantissa_selector #(
C_sign = 1,
C_EXP = 8,
C_FRAC = 7
)( 
    input logic clk,
    input logic a_sign,
    input logic b_sign,
    input logic [C_FRAC:0] a_mantissa,
    input logic [C_FRAC:0] b_mantissa,
    input logic exp_agtb,
    input logic equal,
    output logic larger_sign,
    output logic [C_FRAC:0] larger_mantissa,
    output logic larger_data,
    output logic [C_FRAC:0] smaller_mantissa
); 
    logic [C_FRAC:0] a_mantissa_buffer;
    logic [C_FRAC:0] b_mantissa_buffer;

    logic a_sign_buffer,b_sign_buffer;
    logic larger_data_buffer;
  //  logic [C_FRAC:0] larger_mantissa_pre;
    logic larger_sign_pre,larger_sign_middle,larger_sign_middle1;
    always_ff@(posedge clk)
    begin
    a_mantissa_buffer <= a_mantissa;
    b_mantissa_buffer <= b_mantissa;
    a_sign_buffer <= a_sign;
    b_sign_buffer <= b_sign;
    larger_data_buffer <= larger_data;
   // larger_mantissa <= larger_mantissa_pre;
   // larger_sign_pre <= larger_data?a_sign : b_sign;          
    larger_sign_middle <= larger_data_buffer?a_sign_buffer : b_sign_buffer; //larger_sign_pre;    
    larger_sign_middle1 <= larger_sign_middle;  
    larger_sign <= larger_sign_middle1;        
    end    
    always_comb begin
    if(exp_agtb)  larger_data = 1;
    else if(equal) larger_data = a_mantissa[C_FRAC-1:0] > b_mantissa[C_FRAC-1:0];
    else larger_data = 0;
    end
    
    always_comb begin 
    larger_mantissa = larger_data_buffer ? a_mantissa_buffer:b_mantissa_buffer;            
    smaller_mantissa = larger_data ? b_mantissa:a_mantissa;           
    end
endmodule