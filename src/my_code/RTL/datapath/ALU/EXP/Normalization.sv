`timescale 1ns/1ps
module Normalization#(
parameter data_out_C_MANT = 7
)(
input logic clk,
input logic sign,
input logic special,
input logic is_NAN,
input logic is_INF,
input logic special_overflow,
input logic [7:0] exp,
input logic [data_out_C_MANT-1:0] mantissa,
output logic [7:0] exp_end,
output logic [data_out_C_MANT-1:0] mantissa_end
    );
    logic [7:0] exp_end_special,exp_end_special_buffer,exp_end_pre,exp_end_pre_buffer;
    logic [data_out_C_MANT-1:0] mantissa_end_special,mantissa_end_special_buffer,mantissa_end_pre,mantissa_end_pre_buffer;
    logic special_end,special_end_buffer;
    logic sign_buffer,sign_buffer1;
    logic [3:0] shift,shift_buffer;
    logic [7:0] exp_buffer,exp_buffer1;
    logic [data_out_C_MANT-1:0] mantissa_buffer;
    logic [data_out_C_MANT+1:0] mantissa_all,mantissa_all_buffer;
    logic [data_out_C_MANT+1:0] mantissa_shift,mantissa_shift_buffer,mantissa_shift_buffer1;
    assign shift = ~exp + 2'b10;
    assign mantissa_all = {1'b1,mantissa,1'b0};
   // assign mantissa_shift = mantissa_all >> (shift);
    assign mantissa_shift_buffer = mantissa_all_buffer>>(shift_buffer);
    always_ff@(posedge clk) begin
    sign_buffer<= sign;
    sign_buffer1 <= sign_buffer;
    //special_buffer<= special;
    //is_NAN_buffer<= is_NAN;
   // is_INF_buffer<= is_INF;
   // special_overflow_buffer<= special_overflow;
    exp_buffer <= exp;
    exp_buffer1 <= exp_buffer;
    mantissa_buffer <= mantissa;
    mantissa_all_buffer <= mantissa_all;
    //mantissa_shift_buffer <= mantissa_shift;
    shift_buffer <= shift;
    special_end_buffer <= special_end;
    exp_end_special_buffer <= exp_end_special;
    mantissa_end_special_buffer <= mantissa_end_special;
    
    exp_end_pre_buffer <= exp_end_pre;
    mantissa_end_pre_buffer <= mantissa_end_pre;
    mantissa_shift_buffer1 <= mantissa_shift_buffer;
    end
    
    always_comb begin
    special_end = 0;
    mantissa_end_special = 0;
    exp_end_special = 0;
    if(is_NAN) begin
    special_end = 1; 
    exp_end_special = 8'd255;
    mantissa_end_special = {1'b1,{(data_out_C_MANT-1){1'b0}}};
    end else if(is_INF) begin
    special_end = 1; 
    exp_end_special = sign?8'd0:8'd255;
    //mantissa_end_special = 'd0;
    end else if(special) begin
    special_end = 1; 
    exp_end_special = 8'b01111111;
    //mantissa_end_special = 'd0;
    end else if(special_overflow) begin
    special_end = 1; 
    exp_end_special = sign?8'd0:8'd255;
    //mantissa_end_special = 'd0;
    end end
    /*
    always_comb begin
    exp_end = exp_buffer;
    mantissa_end = mantissa_buffer;
    if(special_end_buffer)   begin 
    exp_end = exp_end_special_buffer;
    mantissa_end = mantissa_end_special_buffer;
    end else if(sign_buffer&&((exp_buffer == 8'd0) || exp_buffer[7])) begin
    exp_end = 8'd0;
    mantissa_end = mantissa_shift_buffer[data_out_C_MANT:1] + mantissa_shift_buffer[0];
    end end
    */
    always_comb begin
    exp_end_pre = exp_buffer;
    mantissa_end_pre = mantissa_buffer;
    if(special_end_buffer)   begin 
    exp_end_pre = exp_end_special_buffer;
    mantissa_end_pre = mantissa_end_special_buffer;
    end /*else if(sign_buffer&&((exp_buffer == 8'd0) || exp_buffer[7])) begin
    exp_end_pre = 8'd0;
    mantissa_end_pre = mantissa_shift_buffer[data_out_C_MANT:1] + mantissa_shift_buffer[0];
    end */end
    
    always_comb begin
    exp_end = exp_end_pre_buffer;
    mantissa_end = mantissa_end_pre_buffer;
    if(sign_buffer1&&((exp_buffer1 == 8'd0) || exp_buffer1[7])) begin
    exp_end = 8'd0;
    mantissa_end = mantissa_shift_buffer1[data_out_C_MANT:1] + mantissa_shift_buffer1[0];
    end 
    end
    
    
endmodule
/*
always_comb begin
    if(is_NAN_buffer) begin
    exp_end = 8'd255;
    mantissa_end = {1'b1,{(data_out_C_MANT-1){1'b0}}};
    end
    else if(is_INF_buffer) begin
    exp_end = sign_buffer?8'd0:8'd255;
    mantissa_end = 'd0;
    end else if(special_buffer) begin
    exp_end = 8'b01111111;
    mantissa_end = 'd0;
    end else if(special_overflow_buffer) begin
    exp_end = sign_buffer?8'd0:8'd255;
    mantissa_end = 'd0;
    end else if(~sign_buffer)   begin 
    exp_end = exp_buffer;
    mantissa_end = mantissa_buffer;
    end else if(sign_buffer) begin
    if((exp_buffer == 8'd0) || exp_buffer[7]) begin
    exp_end = 8'd0;
    mantissa_end = mantissa_shift_buffer[data_out_C_MANT:1] + mantissa_shift_buffer[0];
    end else begin
    exp_end = exp_buffer;
    mantissa_end = mantissa_buffer;
    end end end
*/