`timescale 1ns/1ps
import axi_pkg::*;
module AXI_AR_buffer#(
//parameter idwidth = id_width_default,
parameter idwidth = 12,
parameter axi_full_addr_width=axi_full_addr_width_default,
parameter OUTSTANDIG_WIDTH = 32
)(
input logic aclk,
input logic rst,
input logic r_last,
input logic r_ready,
input logic r_valid,
input logic ar_valid,
input logic [idwidth-1:0] ar_id,
input  axi_pkg::size_t  ar_size,
input  axi_pkg::len_t  ar_len,
input logic [axi_full_addr_width-1:0] ar_addr,
input  axi_pkg::burst_t  ar_burst,
output logic [idwidth-1:0]current_ar_id,
output logic ar_have,
output logic ar_addr_change,
output logic [axi_full_addr_width-1:0]ar_addr_to_Controller,

output logic ar_ready,
output axi_pkg::size_t current_ar_size,
output axi_pkg::len_t current_ar_len,
output logic [axi_full_addr_width-1:0] current_ar_addr,
output axi_pkg::burst_t current_ar_burst
);
logic [idwidth-1:0] ar_id_buffer;
 axi_pkg::size_t  ar_size_buffer;
 axi_pkg::len_t  ar_len_buffer;
logic [axi_full_addr_width-1:0] ar_addr_buffer;
 axi_pkg::burst_t  ar_burst_buffer;
 
logic wr_en,wr_en_buffer;
logic size_full,len_full,burst_full,addr_full,id_full;
logic size_empty,size_empty_buffer,len_empty,burst_empty,addr_empty,id_empty;
logic read_all_buffers,read_all_buffers_P1; 

always_ff@(posedge aclk) begin
if(rst) begin
read_all_buffers_P1 <= 0;
wr_en_buffer <= 0;
end else begin
read_all_buffers_P1 <= read_all_buffers;
wr_en_buffer <= wr_en;
end end

always_comb begin
ar_addr_to_Controller = '0;
ar_addr_change = 0;
/*if((read_all_buffers_P1&&(~size_empty))) begin
ar_addr_to_Controller = current_ar_addr;
ar_addr_change = 1;
end else*/ if(size_empty && wr_en_buffer) begin
ar_addr_to_Controller = ar_addr_buffer;
ar_addr_change = 1;
end end


always@(posedge aclk or posedge rst) begin 
if(rst) begin
ar_ready <= 1'b0;
end else if((~size_empty)||(ar_ready&&ar_valid))begin
ar_ready <= 1'b0; 
end else if(ar_valid)begin
ar_ready <= 1'b1;
end else begin
ar_ready <= 1'b0;
end end

always_ff@(posedge aclk) begin
size_empty_buffer <= size_empty;
ar_id_buffer<= ar_id;
ar_size_buffer<= ar_size;
ar_len_buffer <=ar_len;
ar_addr_buffer  <= ar_addr;
ar_burst_buffer <= ar_burst;
end

assign ar_have = ~size_empty_buffer;
assign wr_en = ar_ready&&ar_valid;
assign read_all_buffers = r_last&&r_ready;//&&r_valid;


 buffer #(
      .DEPTH (OUTSTANDIG_WIDTH),
      .DWIDTH(SizeWidth)
  ) ar_size_buffer1 (
      .rst  (rst),
      .clk  (aclk),
      .wr_en(wr_en_buffer),
      .rd_en(read_all_buffers_P1),
      .din  (ar_size_buffer),
      .dout (current_ar_size),
      .empty(size_empty),
      .full (size_full)
  );

 buffer #(
      .DEPTH (OUTSTANDIG_WIDTH),
      .DWIDTH(LenWidth)
  ) ar_len_buffer1 (
      .rst  (rst),
      .clk  (aclk),
      .wr_en(wr_en_buffer),
      .rd_en(read_all_buffers_P1),
      .din  (ar_len_buffer),
      .dout (current_ar_len),
      .empty(len_empty),
      .full (len_full)
  );

 buffer #(
      .DEPTH (OUTSTANDIG_WIDTH),
      .DWIDTH(BurstWidth)
  ) ar_burst_buffer1 (
      .rst  (rst),
      .clk  (aclk),
      .wr_en(wr_en_buffer),
      .rd_en(read_all_buffers_P1),
      .din  (ar_burst_buffer),
      .dout (current_ar_burst),
      .empty(burst_empty),
      .full (burst_full)
  );
  
   buffer #(
      .DEPTH (OUTSTANDIG_WIDTH),
      .DWIDTH(axi_full_addr_width)
  ) ar_addr_buffer1 (
      .rst  (rst),
      .clk  (aclk),
      .wr_en(wr_en_buffer),
      .rd_en(read_all_buffers_P1),
      .din  (ar_addr_buffer),
      .dout (current_ar_addr),
      .empty(addr_empty),
      .full (addr_full)
  );
    buffer #(
      .DEPTH (OUTSTANDIG_WIDTH),
      .DWIDTH(idwidth)
  ) ar_id_buffer1 (
      .rst  (rst),
      .clk  (aclk),
      .wr_en(wr_en_buffer),
      .rd_en(read_all_buffers_P1),
      .din  (ar_id_buffer),
      .dout (current_ar_id),
      .empty(id_empty),
      .full (id_full)
  );


endmodule