`timescale 1ns/1ps
import Config_pkg::*;
import axi_pkg::*;
module FIFO_X_Y#(
parameter Compute_time = 64/pipe_line_num,
parameter axi_full_data_width = axi_full_data_width_default,
parameter bigest_parallel_cols = bigest_parallel_cols
)(
input logic clk,
input logic rst,
input logic [1+9:0]addr_RAM,addr_READ_X,addr_READ_Y,
input logic [axi_full_data_width-1:0] wr_data,
input logic [1024/axi_full_data_width-1:0]wr_en_X,wr_en_Y,
input logic [axi_full_data_width/8 - 1:0] w_strb,
input logic ALU_out_en,
input logic [1024/(axi_full_data_width)-1:0][axi_full_data_width-1:0] ALU_out_data_1,ALU_out_data_2,
output logic [1024/(axi_full_data_width)-1:0][axi_full_data_width-1:0]rd_data_X,rd_data_Y
    );
 logic [axi_full_data_width-1:0] wr_data_buffer;
 logic [1024/(axi_full_data_width)-1:0][axi_full_data_width-1:0] RAM_X_INPUT,RAM_Y_INPUT;
 logic [axi_full_data_width/8 - 1:0] w_strb_buffer,w_strb_RAM;
 logic [1+9:0]addr_RAM_write_buffer;
 logic [1024/axi_full_data_width-1:0]wr_en_X_REAL,wr_en_Y_REAL,wr_en_X_REAL_buffer,wr_en_Y_REAL_buffer;
 //logic [bigest_parallel_cols-1:0]parallel_choose;
 logic [1024/(axi_full_data_width)-1:0][axi_full_data_width-1:0]RAM_data_X,RAM_data_Y;
 integer m;
 logic ALU_out_en_buffer;
 always_ff@(posedge clk) begin
 rd_data_X <= RAM_data_X;
 rd_data_Y <= RAM_data_Y;
 ALU_out_en_buffer <= ALU_out_en;
 end 
 genvar i,j;

generate
for(i=0;i<1024/axi_full_data_width;i++) begin 
assign RAM_X_INPUT[i] = ALU_out_en_buffer ? ALU_out_data_1[i]:wr_data_buffer;
assign RAM_Y_INPUT[i] = ALU_out_en_buffer ? ALU_out_data_2[i]:wr_data_buffer;
end
endgenerate
assign w_strb_RAM =  ALU_out_en_buffer ? {(axi_full_data_width/8){1'b1}}:w_strb_buffer;
always_ff@(posedge clk) begin
w_strb_buffer <= w_strb;
wr_en_X_REAL_buffer <= wr_en_X_REAL;
wr_en_Y_REAL_buffer <= wr_en_Y_REAL;
addr_RAM_write_buffer <= addr_RAM;
wr_data_buffer <= wr_data;
end
 generate   
 for(i=0;i<1024/axi_full_data_width;i++) begin 
 assign wr_en_X_REAL[i] = wr_en_X[i] || ALU_out_en;//&&parallel_choose[j];
 assign wr_en_Y_REAL[i] = wr_en_Y[i] || ALU_out_en;//&&parallel_choose[j];
 RAM_HUGE#(
 .DATA_WIDTH(axi_full_data_width),
 .ADDR_WIDTH(1+10)
 ) RAM_X(
 .clk(clk),                        
 .we(wr_en_X_REAL_buffer[i]),      
 .we_byte(w_strb_RAM),                   
 .waddr(addr_RAM_write_buffer),      
 .din(RAM_X_INPUT[i]),       
 .raddr(addr_READ_X),//(addr_READ_REAL),   
 .dout(RAM_data_X[i])
 );
 RAM_HUGE#(
 .DATA_WIDTH(axi_full_data_width),           
 .ADDR_WIDTH(1+10)                             
 )
 RAM_Y(
 .clk(clk),       
 .we(wr_en_Y_REAL_buffer[i]),    
 .we_byte(w_strb_RAM),
 .waddr(addr_RAM_write_buffer), 
 .din(RAM_Y_INPUT[i]),   
 .raddr(addr_READ_Y),//(addr_READ_REAL),     
 .dout(RAM_data_Y[i])
 );   
 end 
 endgenerate
 endmodule
/*
generate 
if(bigest_parallel_cols != 1)
 Decoder#(
 .INPUT_WIDTH($clog2(bigest_parallel_cols)),
 .OUTPUT_WIDTH(bigest_parallel_cols)
 )Decoder(
 .in(addr_RAM[$clog2(bigest_parallel_cols)-1:0]),
 .out(parallel_choose)
 );
 else 
 always_comb begin
  parallel_choose = 1'b1;
 end
 endgenerate*/