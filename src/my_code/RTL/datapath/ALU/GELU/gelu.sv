//(*use_dsp = "yes"*)
`timescale 1ns/1ps
module gelu(
input logic clk,
input logic gelu_sign,
input logic [15:0] bf16_in,
output logic special_sign,
output logic [15:0] bf16_out,
output logic [15:0] end_bf16_out
    );
    logic [15:0] end_bf16_out_pre;
    logic [33:0][15:0] end_bf16_out_buffer;
    logic [33:0] special_sign_buffer;
    logic special_sign_pre;
    integer i;
    logic [15:0] end_bf16_out_LUT,end_bf16_out_LUT_buffer;
    logic stage1,stage2,stage1_buffer,stage2_buffer,stage2_buffer1;//,stage3;
    logic [15:0][15:0]bf16_in_buffer;
    logic minus;
    assign stage1 = gelu_sign && minus && (bf16_in_buffer[1][14:7] >= 130 && bf16_in_buffer[1][14:7] < 255);
    assign stage2 = gelu_sign && (bf16_in_buffer[1][14:7] >= 127 && bf16_in_buffer[1][14:7] <= 130);
    assign special_sign = special_sign_buffer[29];
    assign end_bf16_out = end_bf16_out_buffer[29];
    always_ff@(posedge clk) begin
    end_bf16_out_LUT_buffer <= end_bf16_out_LUT;///4
    stage1_buffer <= stage1;
    stage2_buffer <= stage2;
    stage2_buffer1 <= stage2_buffer;
    minus <= bf16_in_buffer[0][15];
    special_sign_pre <= stage1_buffer
    ||stage2_buffer;//stage3_buffer1;
//||stage3;
    end
    always_ff@(posedge clk) begin
    special_sign_buffer[0] <= special_sign_pre;
    end_bf16_out_buffer[0] <=  end_bf16_out_pre;
    for(i=0;i<33;i++) begin
    special_sign_buffer[i+1] <= special_sign_buffer[i];
    end_bf16_out_buffer[i+1] <= end_bf16_out_buffer[i];
    end
    bf16_in_buffer[0] <= bf16_in;
    for(i=0;i<33;i++) begin
    bf16_in_buffer[i+1] <= bf16_in_buffer[i];
    end
    end
    always_comb begin
    end_bf16_out_pre = 0;
    if(stage2_buffer1) end_bf16_out_pre = end_bf16_out_LUT_buffer;///4
    end
    
    X_mul_1650 X_mul_1650(///1.650
     .clk(clk),
     .bf16_in(bf16_in_buffer[0]),
     .bf16_out(bf16_out)
    );    
    logic [9:0] addr_in;
    assign addr_in ={bf16_in_buffer[1][15],(bf16_in_buffer[1][8:7]+1),bf16_in_buffer[1][6:0]};///2
    RAM_GELU #
   (
   .data_width(16),
   .addr_width(10)
    )RAM_GELU_1TO16(
    .clk(clk),
    .addr(addr_in), 
    .dout(end_bf16_out_LUT)///3
    );
    
endmodule
