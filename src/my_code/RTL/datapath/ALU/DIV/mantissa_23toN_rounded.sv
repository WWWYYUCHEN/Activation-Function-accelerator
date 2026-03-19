`timescale 1ns/1ps
module mantissa_23toN_rounded #(
    parameter  FRAC_OUT = 16, 
    localparam  OUTPUT_WIDTH = 1 + 8 + FRAC_OUT  
)(
    input  logic clk,
    input  logic [31:0] fp32_in,     
    output logic [OUTPUT_WIDTH-1:0] fp32_out
);
    logic sign;
    logic [7:0] exp;
    logic [22:0] mant;
    
    assign sign = fp32_in[31];
    assign exp  = fp32_in[30:23];
    assign mant = fp32_in[22:0];
    
    localparam int ROUND_IDX  = 23 - FRAC_OUT - 1;  
    localparam int GUARD_IDX  = ROUND_IDX + 1;    
    
    logic round_up;
    assign round_up = mant[ROUND_IDX] && (mant[GUARD_IDX] || |mant[ROUND_IDX-1:0]);
    
    (* use_dsp = "yes" *) logic [FRAC_OUT+7:0] exp_mant_combined;
    assign exp_mant_combined = {exp, mant[22:GUARD_IDX]} + round_up;

    logic [7:0] exp_out;
    logic [FRAC_OUT-1:0] mant_out;
    assign exp_out  = exp_mant_combined[FRAC_OUT+7 : FRAC_OUT];  
    assign mant_out = exp_mant_combined[FRAC_OUT-1 : 0];        
    
    always_ff @(posedge clk) begin
        fp32_out   <= {sign, exp_out, mant_out};
    end

endmodule