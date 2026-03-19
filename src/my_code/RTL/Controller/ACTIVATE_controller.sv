`timescale 1ns/1ps
import axi_pkg::*;
module ACTIVATE_controller#(
parameter axi_full_data_width = axi_full_data_width_default,
parameter axi_full_addr_width = axi_full_addr_width_default
)(
    input  logic        rst,                
    clk,
    input logic read_compute_done,
    input logic aw_addr_change,
    input logic [axi_full_addr_width-1:0]aw_addr_to_Controller,
    input axi_pkg::burst_t burst_type,
    input axi_pkg::size_t aw_size,
    input logic [9:0] D_size,
    input logic [2:0] Activate_type,
    input logic master_write_over,reset_Compute,
    input logic aw_handshake,
    input logic w_handshake,
   // input logic r_CFG_handshake,
    output logic read_all_buffers,
    output logic addr_en,
    output logic rd_en,
    output logic [2:0] cs,ns, // Next state and current state
    output logic [1024/axi_full_data_width-1:0] wr_en_FIFO,
    input logic [axi_full_addr_width-1:0]current_addr,
    input logic END_COMPUTE,
    output logic [axi_full_addr_width-1:0] next_addr           
    );
    axi_pkg::size_t aw_size_buffer;
    axi_pkg::burst_t burst_type_buffer;
    //logic END_COMPUTE;
    logic [7:0] transfer_bytes;
    logic clr_count; 
    logic [$clog2(1024/axi_full_data_width):0] count ;
    logic [9:0] count_data_in;
    logic [$clog2(axi_full_data_width/8):0] addr_add;
    localparam IDLE = 3'b000;
    localparam PREFETCH = 3'b001;
    localparam CONFIG_TYPE = 3'b010;   
    localparam COMPUTE = 3'b011;
    localparam DONE = 3'b100;
    
    axi_arsize_translator #(
 .AXI_DATA_WIDTH(axi_full_data_width)
)axi_arsize_translator(
 .ar_size(aw_size_buffer),
 .transfer_bytes(transfer_bytes)
);
   always_ff@(posedge clk) begin
   aw_size_buffer <= aw_size;
   burst_type_buffer <= burst_type;
   end
    
    always_ff@(posedge clk or posedge rst) begin
    if(rst||clr_count) count <= '0;
    else if(count!=(1024/axi_full_data_width-1) && w_handshake) 
    count <= count + 1;
    else if(count == (1024/axi_full_data_width-1) && w_handshake)
    count <= 0;   
    end
 
    always_ff@(posedge clk or posedge rst) begin
    rd_en <= 0;
    if(rst||clr_count) count_data_in <= '0;
    else if(count_data_in==D_size) begin
    rd_en <= 0;
    count_data_in <= count_data_in;
    end else if(cs==COMPUTE) begin
    rd_en <= 1;
    count_data_in <= count_data_in+1;   
    end end
    
    assign wr_en_FIFO = {{(1024/axi_full_data_width-1){1'b0}},1'b1}<<(current_addr[$clog2(axi_full_data_width/8)+$clog2(1024/axi_full_data_width)-1:$clog2(axi_full_data_width/8)]);
    //assign END_COMPUTE = ((count_pipeline_out+1)==(D_size/2));
    always_comb begin
    addr_add = '0;
    if(burst_type_buffer == BURST_INCR)
    addr_add = transfer_bytes;
    else if(burst_type_buffer == BURST_FIXED)
    addr_add = '0;
    end
    
   always_comb begin
    // Default assignments
    addr_en = 0;
    next_addr = '0;
    clr_count = 0;
    ns = IDLE;
    read_all_buffers = 0;
    // State machine logic
    case (cs)
      IDLE:
      if(master_write_over)begin
      addr_en = 1;
      next_addr = '0;
      ns = CONFIG_TYPE;
      end else if (~aw_handshake) begin
      ns = IDLE;
      end  else if(aw_handshake)begin
      clr_count = 1;
      addr_en = 1;
      next_addr = aw_addr_to_Controller;
      ns = PREFETCH;
      end

      PREFETCH:
      if(master_write_over)begin
      addr_en = 1;
      next_addr = '0;
      ns = CONFIG_TYPE;
      end else if(aw_addr_change) begin
      addr_en = 1;
      next_addr = aw_addr_to_Controller;
      ns = PREFETCH;
      end else if(w_handshake)begin//if(count==(1024/axi_full_data_width-1) && w_handshake)begin
      addr_en = 1;
      next_addr = current_addr+addr_add;
      ns = PREFETCH;
      end else begin
      addr_en = 1;
      next_addr = current_addr;
      ns = PREFETCH;
      end 
      
      CONFIG_TYPE:
      if(|Activate_type) begin
      addr_en = 1;
      //next_addr = current_addr+1;
      ns = COMPUTE;
      end else begin
      addr_en = 1;
      ns = CONFIG_TYPE;
      end
      
      COMPUTE:
      if (END_COMPUTE) begin
      read_all_buffers = 1;
      addr_en = 1;
      ns = DONE;
      end else begin
      addr_en = 1;
      ns = COMPUTE;
      end

      DONE:
      if (read_compute_done) begin
      ns = IDLE;
      end else begin
      ns = DONE;
      end
    endcase
  end
    
    always_ff @(posedge clk or posedge rst) begin
    if (rst||reset_Compute) cs <= IDLE;  // Reset current state to IDLE
    else  cs <= ns;  // Transition to next state
    end
    endmodule


