`timescale 1ns/1ps
module X_TIME_LOG2E#(
parameter data_in_C_SIGN = 1,
parameter data_in_C_EXP = 8,
parameter data_in_C_MANT = 7)
(
input logic clk,
input logic [data_in_C_SIGN + data_in_C_EXP + data_in_C_MANT -1:0] bf16_in,
output logic [26:0] result
    );
    logic [data_in_C_SIGN + data_in_C_EXP + data_in_C_MANT -1:0] bf16_in_buffer;
    logic [26:0] result_buffer_1,result_buffer_2,result_buffer_3,result_pre;
    logic [data_in_C_MANT-1:0] addr;
    logic [18:0] look_up_table_out,look_up_table_out_buffer;
    logic sign;
    logic [data_in_C_EXP-1:0] exp;
    logic [17:0] frac;
   // assign addr = {(|bf16_in[data_in_C_EXP + data_in_C_MANT -1:data_in_C_MANT]),bf16_in[data_in_C_MANT-1:0]};
    assign addr = {bf16_in[data_in_C_MANT-1:0]};
    assign sign = bf16_in_buffer[data_in_C_SIGN + data_in_C_EXP + data_in_C_MANT -1];
    assign exp = bf16_in_buffer[data_in_C_EXP + data_in_C_MANT - 1:data_in_C_MANT] + look_up_table_out_buffer[18];
    assign frac = look_up_table_out_buffer[17:0];
    
    assign result_buffer_1 = {sign,8'b11111111,18'b10000_00};
    assign result_buffer_2 = {sign,8'b11111111,18'b00000_00};
    assign result_buffer_3 = {sign,exp,frac};
    RAM_EXP#(
    .data_width(19),
    .addr_width(data_in_C_MANT)
    )RAM_EXP
    (
   .clk(clk),
  //.we(1'b0),        
   .addr(addr), 
  // .din('d0),  
   .dout(look_up_table_out)
    );
    
    always_ff@(posedge clk) begin
    result <= result_pre;
    bf16_in_buffer <= bf16_in;
    look_up_table_out_buffer <= look_up_table_out;
    end
    always_comb begin
    if(bf16_in_buffer[data_in_C_EXP + data_in_C_MANT -1:data_in_C_MANT]=={data_in_C_EXP{1'b1}} && (|bf16_in_buffer[data_in_C_MANT-1:0])) begin
    result_pre =result_buffer_1;
    end else if(bf16_in_buffer[data_in_C_EXP + data_in_C_MANT -1] && (|(bf16_in_buffer[(data_in_C_EXP + data_in_C_MANT -2):(data_in_C_EXP + data_in_C_MANT -5)]))) begin 
    result_pre =result_buffer_2;
    end else begin
    result_pre = result_buffer_3;
    end end
    
    
endmodule
