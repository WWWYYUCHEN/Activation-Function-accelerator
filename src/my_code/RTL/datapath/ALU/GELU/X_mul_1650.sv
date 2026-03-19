`timescale 1ns/1ps
module X_mul_1650(///1.650
input logic clk,
input logic [15:0] bf16_in,
output logic [15:0] bf16_out
    );    

logic sign,sign_buffer,sign_buffer1;
logic exp_254,exp_254_buffer;
logic [7:0] exp_pre,exp_buffer,exp_OUT,exp_OUT_buffer;
logic [6:0] frac_pre;
logic [7:0] LUT_OUT,LUT_OUT_buffer,LUT_OUT_buffer1;
assign exp_254 = (exp_pre == 8'b11111111);
assign sign = bf16_in[15];
assign exp_pre = bf16_in[14:7];
assign frac_pre = bf16_in[6:0];  
assign exp_OUT = exp_buffer + ((~(exp_buffer[7:6] == 2'b11))&&LUT_OUT_buffer[7]);
always_ff@(posedge clk) begin
exp_254_buffer <= exp_254;
sign_buffer <= ~sign;
sign_buffer1 <= sign_buffer;
exp_buffer <= exp_pre;
exp_OUT_buffer <= exp_OUT;
LUT_OUT_buffer <= LUT_OUT;
LUT_OUT_buffer1 <= exp_254_buffer? 8'd0:LUT_OUT_buffer;
end

RAM_1650 #
(
.data_width(8),
.addr_width(7)
)RAM_sqrt_8divPI(
.clk(clk),
//.we(1'b0),        
.addr(frac_pre), 
//.din('0),  
.dout(LUT_OUT));

assign bf16_out = {sign_buffer1,exp_OUT_buffer,LUT_OUT_buffer1[6:0]};


endmodule
