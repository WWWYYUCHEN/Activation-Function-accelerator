`timescale 1ns/1ps
module Normal_sqrt#(
parameter C_sign = 1,
parameter C_EXP = 8,//Don't change it
parameter C_FRAC_in= 7,
parameter C_FRAC_out= 7
)(
input logic clk,
input logic is_NAN,is_INF,is_zero,
input logic [C_EXP-1:0]exp_part,
input logic [C_FRAC_out:0]frac_part,
output logic [C_sign+C_EXP+C_FRAC_out-1:0] sqrt_out
    );
    logic [C_EXP-1:0]exp_part_buffer;      
    logic [C_FRAC_out:0]frac_part_buffer;  
    logic is_NAN_buffer,is_INF_buffer,is_zero_buffer;
    logic [$clog2(C_FRAC_out+1)-1:0] cnt_o,cnt_o_buffer;
    lzc#(
    .MODE(1),
    .WIDTH(C_FRAC_out+1),
    .CNT_WIDTH($clog2(C_FRAC_out+1))
    )lzc(
    .in_i(frac_part),
    .cnt_o(cnt_o)
    ); 
    always_ff@(posedge clk) begin
    exp_part_buffer <= exp_part;
    frac_part_buffer <= frac_part;
    is_NAN_buffer <= is_NAN;
    is_INF_buffer <= is_INF;
    is_zero_buffer <= is_zero;
    cnt_o_buffer <= cnt_o;
    end
    
    always_comb begin
    sqrt_out = '0;
    if(is_INF_buffer) begin
    sqrt_out = {9'b011111111,{C_FRAC_out{1'b0}}};
    end else if(is_NAN_buffer) begin
    sqrt_out = {9'b011111111,1'b1,{(C_FRAC_out-1){1'b0}}};
    end else if(frac_part_buffer[C_FRAC_out]) begin
    sqrt_out = {1'b0,exp_part_buffer,frac_part_buffer[(C_FRAC_out-1):0]};
    end else if(~frac_part_buffer[C_FRAC_out]) begin
    sqrt_out = {1'b0,(exp_part_buffer-cnt_o_buffer),(frac_part_buffer[C_FRAC_out-1:0]<<cnt_o_buffer)};
    end end
endmodule
