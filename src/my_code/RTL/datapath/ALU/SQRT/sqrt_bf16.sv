`timescale 1ns/1ps
(*use_dsp = "yes"*)
module sqrt_bf16#(
C_sign = 1,
C_EXP = 8,//Don't change it
C_FRAC_in = 9,
C_FRAC_out = 9
)(
   input logic clk,
   input logic [C_sign + C_EXP + C_FRAC_in -1:0] bf16_in,
   output logic [C_sign + C_EXP + C_FRAC_out -1:0] bf16_out
    );
    logic [C_EXP-1:0] exp,exp_part,exp_part_buffer;
    logic [C_FRAC_in-1:0] frac;
    logic [C_FRAC_out-1:0]frac_part,frac_part_buffer;
    logic [C_FRAC_in+1:0] addr_in;
    logic is_normal,is_normal_buffer;
    logic is_NAN,is_INF,is_zero;  
    logic is_NAN_buffer,is_INF_buffer,is_zero_buffer;    
    assign exp = bf16_in[C_EXP+C_FRAC_in-1:C_FRAC_in];
    assign frac = bf16_in[C_FRAC_in-1:0];
    assign addr_in = {exp[0],(|(exp)),frac};/// 00  not_normal     01   jishu     10  000    11  oushu
    always_ff@(posedge clk) begin
    is_NAN_buffer <= is_NAN;
    is_INF_buffer <= is_INF;
    is_zero_buffer <= is_zero;
    is_normal_buffer <= is_normal;
    is_NAN <= (exp==8'b11111111)&&(|frac);
    is_INF <= (exp==8'b11111111)&&(~|frac);
    is_zero <= (exp == '0 && frac =='0);
    is_normal <= (|exp);
    exp_part_buffer <= exp_part;
    frac_part_buffer <= frac_part;
    end
    always_ff@(posedge clk) begin 
    if(exp==8'd0) begin
    exp_part <= 8'b01000000;
    end else begin 
    exp_part <= (exp + 127)>>1;
    end end
    RAM_sqrt #(
    .data_width(C_FRAC_out),
    .addr_width(C_FRAC_in+2)
)RAM(  
    .clk(clk),
   // .we(1'b0),        
    .addr(addr_in), 
   // .din('d0),  
    .dout(frac_part)
);

    Normal_sqrt #(
.C_sign(C_sign),
.C_EXP(C_EXP),//Don't change it
.C_FRAC_in(C_FRAC_in),    
.C_FRAC_out(C_FRAC_out)    

)Normal(
   .clk(clk),
   .is_NAN(is_NAN_buffer),
   .is_INF(is_INF_buffer),
   .is_zero(is_zero_buffer),
   .exp_part(exp_part_buffer),
   .frac_part({is_normal_buffer,frac_part_buffer}),
   .sqrt_out(bf16_out) 
    );
    
endmodule
