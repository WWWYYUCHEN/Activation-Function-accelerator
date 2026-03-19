`timescale 1ns/1ps
import Config_pkg::*;
import axi_pkg::*; 
module CSR#(
parameter axi_lite_addr_width = axi_lite_addr_width_default,
parameter axi_lite_data_width = axi_lite_data_width_default
)(
    input logic clk,
    input logic aclk,
    input logic rst,
    input logic CSR_bus_read_en,
    CSR_bus_write_en,
    input logic read_all_buffers,
    input logic [2:0] accelerator_cs,
    input logic [axi_lite_data_width-1:0] CSR_bus_wr_data,
    input logic [axi_lite_addr_width-1:0] 
    CSR_bus_waddr,CSR_bus_raddr,
    output logic [2:0] Activate_type,/// 001MUL   010ADD  011softmax  100LayerNorm  101RMSNorm  110SiLU  111GELU
    output logic [axi_lite_data_width-1:0] CSR_bus_rd_data,
    output logic [6:0] Nsize,
    output logic [9:0] Dsize,
    output logic master_write_over,
    output logic reset_Compute
    //output logic conf_empty_buffer
);
  logic over_compute,over_compute_buffer;
  logic conf_empty;
  logic tile_dimension_wr_en,strat_wr_en;  // Read enable for tile_dimension buffer
  logic tile_dimension_wr_en_buffer,strat_wr_en_buffer;
  logic [axi_lite_data_width-1:0] tile_dimension,tile_dimension_buffer1,start_compute_reg;  // Data output for tile_dimension buffer
  logic tile_dimension_buff_empty,start_buff_empty;  // Empty status for tile_dimension buffer
  logic tile_dimension_buff_full,start_buff_full;  // Full status for tile_dimension buffer
  logic [axi_lite_data_width-1:0] CSR_bus_wr_data_buffer;
  
  always_ff@(posedge aclk) begin
  tile_dimension_buffer1 <= tile_dimension;
  CSR_bus_wr_data_buffer <= CSR_bus_wr_data;
  tile_dimension_wr_en_buffer <= tile_dimension_wr_en;
  strat_wr_en_buffer <= strat_wr_en;
  end
  
  buffer #(
      .DEPTH (2),
      .DWIDTH(axi_lite_data_width)
  ) tile_dimension_buffer (
      .rst  (rst),
      .clk  (aclk),
      .wr_en(tile_dimension_wr_en_buffer),
      .rd_en(read_all_buffers),
      .din  (CSR_bus_wr_data_buffer),
      .dout (tile_dimension),
      .empty(tile_dimension_buff_empty),
      .full (tile_dimension_buff_full)
  );
    buffer #(
      .DEPTH (2),
      .DWIDTH(axi_lite_data_width)
  ) tile_start_buffer (
      .rst  (rst),
      .clk  (aclk),
      .wr_en(strat_wr_en_buffer),
      .rd_en(read_all_buffers),
      .din  (CSR_bus_wr_data_buffer),
      .dout (start_compute_reg),
      .empty(start_buff_empty),
      .full (start_buff_full)
  );
assign over_compute = (accelerator_cs==3'd4);
  always_comb begin
    tile_dimension_wr_en = 0;
    strat_wr_en = 0;
    if (CSR_bus_write_en)
      case (CSR_bus_waddr[$clog2(axi_lite_data_width/8)])///clog2(axi_lite_data_width/8)
        1'b1 : tile_dimension_wr_en= 1;  
        1'b0 : strat_wr_en= 1;     
      endcase 
  end
  always_comb begin
     CSR_bus_rd_data = 0;
    if (CSR_bus_read_en)
      case (CSR_bus_raddr[$clog2(axi_lite_data_width/8)])
         1'b1 : CSR_bus_rd_data = tile_dimension_buffer1;//tile_dimension;
         1'b0 : CSR_bus_rd_data = {{(axi_lite_data_width-2){1'b0}},over_compute_buffer,master_write_over};//start_compute_reg[0]};
      endcase
  end
  assign conf_empty =  
   tile_dimension_buff_empty||start_buff_empty;
         
  always@(posedge clk or posedge rst) begin 
  if(rst) begin
  Nsize <= '0;
  Dsize <= '0;
  Activate_type <= '0;
  reset_Compute <= '0; end
  else if(read_all_buffers) begin
  Nsize <= '0;
  Dsize <= '0;
  Activate_type <= '0;
  reset_Compute <= 0;
  end else if(~conf_empty) begin
   Nsize <= tile_dimension[6:0];
   Dsize <= tile_dimension[16:7];
   Activate_type <= tile_dimension[19:17];
   reset_Compute <= tile_dimension[21];
  end
  end
  
  always@(posedge aclk /*or posedge rst*/) begin 
  over_compute_buffer <= over_compute;
  if(rst) begin
  master_write_over <= 0;
  end  else if(start_buff_empty||read_all_buffers) begin
  master_write_over <= 0;
  end else if(~start_buff_empty) begin
  master_write_over <= start_compute_reg[0];
  end
  end
  
  /*always@(posedge clk or posedge rst) begin
   if(rst) begin
   conf_empty_buffer <= 1;
   end  else begin
   conf_empty_buffer <= conf_empty;
   end
   end*/
endmodule
