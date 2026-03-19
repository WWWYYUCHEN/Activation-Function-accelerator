`timescale 1ns/1ps
module fpu_mul#(
parameter C_SIGN = 1, 
parameter C_EXP = 8,
parameter C_MANT = 16
)(
    input logic clk,
    input logic [C_EXP+C_MANT+C_SIGN-1:0] a, b,
    output logic [C_EXP+C_MANT+C_SIGN-1:0] result
    );
    logic [31:0] a_reg,b_reg,result_fpu,result_reg;
    logic valid;
    always_ff@(posedge clk) begin
    a_reg <= {a,{(23-C_MANT){1'b0}}};///4
    b_reg <= {b,{(23-C_MANT){1'b0}}};
    result_reg <= result_fpu;///8
    end
    
        floating_point_0 u_fp_add (
        .aclk                   (clk),
        .s_axis_a_tvalid (1),
        .s_axis_a_tdata         (a_reg),
        .s_axis_b_tvalid (1),
        .s_axis_b_tdata         (b_reg),
        .m_axis_result_tvalid   (valid),
        .m_axis_result_tdata    (result_fpu)///7
    );
    
    mantissa_23toN_rounded #(
    .FRAC_OUT(C_MANT)
    ) mantissa_23toN_rounded(
    .clk(clk),
    .fp32_in(result_reg),     
    .fp32_out(result)///9
    );
    
    
endmodule
