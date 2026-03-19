`timescale 1ns/1ps
(*use_dsp = "no"*)
module mantissa_aligner#(
C_sign = 1,
C_EXP = 8,
C_FRAC = 7
)(
    input logic clk,
    input logic [C_FRAC:0] smaller_mantissa,
    input logic [$clog2(C_FRAC+2)-1:0] exp_diff,
    input logic big_diff,
    output logic [(C_FRAC + C_FRAC + 2 )- 1:0] aligned_mantissa
);
logic [C_FRAC:0] smaller_mantissa_buffer;
    always_ff@(posedge clk) begin 
     smaller_mantissa_buffer <= smaller_mantissa;//1
     end //end
    always_comb begin 
     if(big_diff) begin
     aligned_mantissa = '0;
     end else begin
     aligned_mantissa = {smaller_mantissa_buffer,{(C_FRAC + 1){1'b0}}} >> exp_diff;
    end end
    
    
endmodule