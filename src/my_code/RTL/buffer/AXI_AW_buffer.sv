`timescale 1ns/1ps
import axi_pkg::*;
module AXI_AW_buffer#(
//parameter idwidth = id_width_default,
parameter idwidth = 12,
parameter axi_full_addr_width = axi_full_addr_width_default,
parameter OUTSTANDIG_WIDTH = 32
)(
input logic aclk,
input logic rst,
input logic w_last,w_valid,
input logic aw_valid,
input logic [idwidth-1:0]aw_id,
input  axi_pkg::size_t  aw_size,
input  axi_pkg::len_t  aw_len,
input logic [axi_full_addr_width-1:0] aw_addr,
input  axi_pkg::burst_t  aw_burst,
output logic aw_addr_change,
output logic [axi_full_addr_width-1:0]aw_addr_to_Controller,

output logic aw_ready,
output logic w_ready,
output axi_pkg::size_t current_aw_size,
output axi_pkg::len_t current_aw_len,
output logic [axi_full_addr_width-1:0] current_aw_addr,
output axi_pkg::burst_t current_aw_burst,
output logic [idwidth-1:0]b_id,
output logic b_valid,
input logic b_ready,
output logic [1:0] b_resp
);
logic [idwidth-1:0]aw_id_buffer;
 axi_pkg::size_t  aw_size_buffer;
 axi_pkg::len_t  aw_len_buffer;
logic [axi_full_addr_width-1:0] aw_addr_buffer;
 axi_pkg::burst_t  aw_burst_buffer;
logic trans_addr;
logic over_aw,over_w;
logic [$clog2(OUTSTANDIG_WIDTH)-1:0]aw_count,w_count;
logic wr_en,wr_en_buffer;
logic size_full,len_full,burst_full,addr_full,id_full;
logic size_empty,len_empty,burst_empty,addr_empty,id_empty;
logic read_all_buffers;
//logic read_all_buffers_P1; 
logic [idwidth-1:0]current_aw_id;

/*always_ff@(posedge clk or posedge rst) begin
if(rst) 
read_all_buffers_P1 <= 0;
else
read_all_buffers_P1 <= read_all_buffers;
end*/

always_comb begin
aw_addr_to_Controller = '0;
aw_addr_change = 0;
/*if((read_all_buffers_P1&&(~size_empty))) begin
aw_addr_to_Controller = current_aw_addr;
aw_addr_change = 1;
end else */if(size_empty && wr_en_buffer) begin
aw_addr_to_Controller = aw_addr_buffer;
aw_addr_change = 1;
end end
///aw_addr_change = (read_all_buffers_P1&&(~size_empty))||(size_empty && );

always@(posedge aclk or posedge rst) begin 
if(rst) begin
aw_ready <= 1'b0;
end else if(~(size_empty)||(aw_ready&&aw_valid))begin
aw_ready <= 1'b0; 
end else if(aw_valid)begin
aw_ready <= 1'b1;
end else begin
aw_ready <= 1'b0;
end end

always_ff@(posedge aclk or posedge rst) begin 
if(rst) begin
w_ready <= 1'b0;
end else if(size_empty||(w_last&&w_ready))begin
w_ready <= 1'b0; 
end else if(w_valid)begin
w_ready <= 1'b1;
end else begin
w_ready <= 1'b0; 
end end

always@(posedge aclk or posedge rst) begin 
if(rst) begin
b_resp <= 2'b00;
b_valid <= 1'b0;
b_id <= '0;
end else if(read_all_buffers)begin
b_resp <= 2'b00;
b_valid <= 1'b1;
b_id <= current_aw_id;
end else if(b_ready&&b_valid)begin
b_resp <= 2'b00;
b_valid <= 1'b0;
b_id <= '0;
end end

always_ff@(posedge aclk or posedge rst) begin
if(rst) begin
aw_count <= '0;
w_count <= '0;
over_aw <= '0;
over_w <= '0;
end
else begin
if(wr_en)
if(aw_count == {$clog2(OUTSTANDIG_WIDTH){1'b1}}) begin
aw_count <= aw_count + 1;
over_aw <= over_aw + 1;
end else begin
aw_count <= aw_count + 1;
end
if(read_all_buffers)
if(w_count == {$clog2(OUTSTANDIG_WIDTH){1'b1}})begin
w_count <= w_count + 1;
over_w <= over_w + 1;
end else begin
w_count <= w_count + 1;
end end
end

always_ff@(posedge aclk) begin
wr_en_buffer <= wr_en;
aw_size_buffer <= aw_size;
aw_len_buffer <= aw_len;
aw_burst_buffer <= aw_burst;
aw_addr_buffer <= aw_addr;
aw_id_buffer <= aw_id;
end

assign wr_en = aw_ready&&aw_valid;
assign read_all_buffers = w_last&&w_ready;//&&w_valid;

 buffer #(
      .DEPTH (OUTSTANDIG_WIDTH),
      .DWIDTH(SizeWidth)
  ) aw_size_buffer1 (
      .rst  (rst),
      .clk  (aclk),
      .wr_en(wr_en_buffer),
      .rd_en(read_all_buffers),
      .din  (aw_size_buffer),
      .dout (current_aw_size),
      .empty(size_empty),
      .full (size_full)
  );

 buffer #(
      .DEPTH (OUTSTANDIG_WIDTH),
      .DWIDTH(LenWidth)
  ) aw_len_buffer1 (
      .rst  (rst),
      .clk  (aclk),
      .wr_en(wr_en_buffer),
      .rd_en(read_all_buffers),
      .din  (aw_len_buffer),
      .dout (current_aw_len),
      .empty(len_empty),
      .full (len_full)
  );

 buffer #(
      .DEPTH (OUTSTANDIG_WIDTH),
      .DWIDTH(BurstWidth)
  ) aw_burst_buffer1 (
      .rst  (rst),
      .clk  (aclk),
      .wr_en(wr_en_buffer),
      .rd_en(read_all_buffers),
      .din  (aw_burst_buffer),
      .dout (current_aw_burst),
      .empty(burst_empty),
      .full (burst_full)
  );
  
   buffer #(
      .DEPTH (OUTSTANDIG_WIDTH),
      .DWIDTH(axi_full_addr_width)
  ) aw_addr_buffer1 (
      .rst  (rst),
      .clk  (aclk),
      .wr_en(wr_en_buffer),
      .rd_en(read_all_buffers),
      .din  (aw_addr_buffer),
      .dout (current_aw_addr),
      .empty(addr_empty),
      .full (addr_full)
  );
  
     buffer #(
      .DEPTH (OUTSTANDIG_WIDTH),
      .DWIDTH(idwidth)
  ) aw_id_buffer1 (
      .rst  (rst),
      .clk  (aclk),
      .wr_en(wr_en_buffer),
      .rd_en(read_all_buffers),
      .din  (aw_id_buffer),
      .dout (current_aw_id),
      .empty(id_empty),
      .full (id_full)
  );


endmodule