`timescale 1ns/1ps
import axi_pkg::*; 
import Config_pkg::*;
(*use_dsp = "no"*)
module Activation_Function_Accelerator#(
parameter ID = 1,
//parameter IDWIDTH = id_width_default,
parameter id_width_default = 12,
parameter OUTSTANDIG_WIDTH = 2,
parameter bigest_parallel_cols = 1,
parameter pipe_line_num = 64,

parameter axi_lite_addr_width = axi_lite_addr_width_default,
parameter axi_lite_data_width = axi_lite_data_width_default,
parameter axi_full_addr_width = axi_full_addr_width_default,
parameter axi_full_data_width = axi_full_data_width_default
)(
    input clk,
   // input aclk,
    input rst_n,
    // Configuration AXI4-Lite SLAVE interface
    input   logic  [axi_lite_addr_width-1:0]     i_cfg_axi_araddr,
    input   axi_pkg::prot_t                           i_cfg_axi_arprot,
    input   logic                                           i_cfg_axi_arvalid,
    output  logic                                          o_cfg_axi_arready,
  
    output  logic  [axi_lite_data_width-1:0]    o_cfg_axi_rdata,
    output  axi_pkg::resp_t                          o_cfg_axi_rresp,
    output  logic                                          o_cfg_axi_rvalid,
    input   logic                                           i_cfg_axi_rready,
  
    input   logic  [axi_lite_addr_width-1:0]     i_cfg_axi_awaddr,
    input   axi_pkg::prot_t                           i_cfg_axi_awprot,
    input   logic                                           i_cfg_axi_awvalid,
    output  logic                                          o_cfg_axi_awready,
  
    input   logic  [axi_lite_data_width-1:0]     i_cfg_axi_wdata,
    input   logic  [axi_lite_data_width/8-1:0]  i_cfg_axi_wstrb,
    input   logic                                           i_cfg_axi_wvalid,
    output  logic                                         o_cfg_axi_wready,
  
    output  axi_pkg::resp_t                         o_cfg_axi_bresp,
    output  logic                                         o_cfg_axi_bvalid,
    input   logic                                           i_cfg_axi_bready,


     // Data AXI4 SLAVE interface
    //input  axi_pkg:: id_t                         i_dat_axi_arid,//// 0
    //logic [IDWIDTH-1:0]  i_dat_axi_arid,
    logic [id_width_default-1:0]  i_dat_axi_arid,
    input  logic  [axi_full_addr_width-1:0] i_dat_axi_araddr,///
    input  axi_pkg::prot_t                       i_dat_axi_arprot,/// 3'b000
    input  axi_pkg::burst_t                     i_dat_axi_arburst,/// axi_pkg::BURST_INCR;
    input  axi_pkg::len_t                        i_dat_axi_arlen,///case({mode_compute,msize})
    input  logic                                      i_dat_axi_arvalid,///
    input  axi_pkg::size_t                       i_dat_axi_arsize,///3'd16
    input  logic                                      i_dat_axi_arlock,/// 1'b0; 
    input  axi_pkg::cache_t                    i_dat_axi_arcache,/// axi_pkg::CACHE_RD_ALLOC
    input  axi_pkg::qos_t                       i_dat_axi_arqos,///4'b0000;
    input  axi_pkg::region_t                   i_dat_axi_arregion,///4'b0000
    output   logic                                       o_dat_axi_arready,///
    //
    //output   axi_pkg:: id_t                         o_dat_axi_rid,
    //output   logic [IDWIDTH-1:0]                  o_dat_axi_rid,
    output   logic [id_width_default-1:0]                  o_dat_axi_rid,
    output   logic  [axi_full_data_width-1:0]  o_dat_axi_rdata,
    output   axi_pkg::resp_t                       o_dat_axi_rresp,
    output   logic                                       o_dat_axi_rvalid,
    output   logic                                       o_dat_axi_rlast,
    input  logic                                      i_dat_axi_rready,
    //
    //input  axi_pkg:: id_t                         i_dat_axi_awid,///0
    //input  logic [IDWIDTH-1:0]                         i_dat_axi_awid,///0
    input  logic [id_width_default-1:0]                         i_dat_axi_awid,///0
    input  logic  [axi_full_addr_width-1:0] i_dat_axi_awaddr,///
    input  axi_pkg::prot_t                       i_dat_axi_awprot,/// 3'b000
    input  axi_pkg::burst_t                     i_dat_axi_awburst,/// axi_pkg::BURST_INCR;
    input  axi_pkg::len_t                        i_dat_axi_awlen,///1'b1
    input  logic                                      i_dat_axi_awvalid,///
    input  axi_pkg::size_t                       i_dat_axi_awsize,///3''d16
    input  logic                                      i_dat_axi_awlock,/// 1'b0; 
    input  axi_pkg::cache_t                    i_dat_axi_awcache,/// axi_pkg::CACHE_WR_ALLOC
    input  axi_pkg::qos_t                       i_dat_axi_awqos,///4'b0000;
    input  axi_pkg::region_t                   i_dat_axi_awregion,///4'b0000;
    output   logic                                       o_dat_axi_awready,
    //
    input  logic  [axi_full_data_width-1:0]         i_dat_axi_wdata, 
    input  logic  [axi_full_data_width/8-1:0]      i_dat_axi_wstrb,///'b1
    input  logic                                               i_dat_axi_wlast,///
    input  logic                                               i_dat_axi_wvalid,
    output   logic                                            o_dat_axi_wready,
    //
   //output   axi_pkg:: id_t                               o_dat_axi_bid,///
   //output   [IDWIDTH-1:0]                              o_dat_axi_bid,///
   //output   [IDWIDTH-1:0]                              o_dat_axi_bid,///
   output   [id_width_default-1:0]                              o_dat_axi_bid,///
   output   axi_pkg::resp_t                            o_dat_axi_bresp,
   output   logic                                            o_dat_axi_bvalid,
   input  logic                                               i_dat_axi_bready
);
localparam Compute_time = 64/pipe_line_num;
logic rst;
assign rst = ~rst_n;
// AXI4 Lite Interfaces
AXI_LITE #(
  .AXI_ADDR_WIDTH (axi_lite_addr_width),
  .AXI_DATA_WIDTH (axi_lite_data_width)
)   io_cfg_port();

// AXI4 Interfaces (Masters)
AXI_BUS #(
  .AXI_ADDR_WIDTH (axi_full_addr_width),
  .AXI_DATA_WIDTH (axi_full_data_width),
  .AXI_ID_WIDTH   (id_width_default),
  .AXI_USER_WIDTH (1) // Unused, but 0 can cause compilation errors
)   io_mem_port();                                                     // TO IOs


// CFG (SLAVE DRIVEN BY DMA)    
assign io_cfg_port.ar_addr =    i_cfg_axi_araddr;
assign io_cfg_port.ar_valid =   i_cfg_axi_arvalid;
assign o_cfg_axi_arready =      io_cfg_port.ar_ready;
assign io_cfg_port.ar_prot =    i_cfg_axi_arprot;
// AW
assign io_cfg_port.aw_addr =    i_cfg_axi_awaddr;
assign io_cfg_port.aw_valid =   i_cfg_axi_awvalid;
assign o_cfg_axi_awready =      io_cfg_port.aw_ready;
assign io_cfg_port.aw_prot =    i_cfg_axi_awprot;
// R
assign io_cfg_port.r_ready =    i_cfg_axi_rready;
assign o_cfg_axi_rdata =        io_cfg_port.r_data;
assign o_cfg_axi_rresp =        io_cfg_port.r_resp;
assign o_cfg_axi_rvalid =       io_cfg_port.r_valid;
// W
assign io_cfg_port.w_data =     i_cfg_axi_wdata;
assign io_cfg_port.w_strb =     i_cfg_axi_wstrb;
assign io_cfg_port.w_valid =    i_cfg_axi_wvalid;
assign o_cfg_axi_wready =       io_cfg_port.w_ready;
// B
assign io_cfg_port.b_ready =    i_cfg_axi_bready;
assign o_cfg_axi_bresp =        io_cfg_port.b_resp;
assign o_cfg_axi_bvalid =       io_cfg_port.b_valid;



// DATA (SLAVE DRIVEN BY DMA)  
 ///// AR (    ??  )
assign io_mem_port.ar_id      = i_dat_axi_arid;
assign io_mem_port.ar_addr    = i_dat_axi_araddr;
assign io_mem_port.ar_len     = i_dat_axi_arlen;
assign io_mem_port.ar_burst   = i_dat_axi_arburst;
assign io_mem_port.ar_valid   = i_dat_axi_arvalid;
assign o_dat_axi_arready      = io_mem_port.ar_ready;
assign io_mem_port.ar_prot    = i_dat_axi_arprot;
assign io_mem_port.ar_size    = i_dat_axi_arsize;
assign io_mem_port.ar_lock    = i_dat_axi_arlock;
assign io_mem_port.ar_cache   = i_dat_axi_arcache;
assign io_mem_port.ar_qos     = i_dat_axi_arqos;
assign io_mem_port.ar_region  = i_dat_axi_arregion;

///// AW (��  ??  )
assign io_mem_port.aw_id      = i_dat_axi_awid;
assign io_mem_port.aw_addr    = i_dat_axi_awaddr;
assign io_mem_port.aw_len     = i_dat_axi_awlen;
assign io_mem_port.aw_burst   = i_dat_axi_awburst;
assign io_mem_port.aw_valid   = i_dat_axi_awvalid;
assign o_dat_axi_awready      = io_mem_port.aw_ready;
assign io_mem_port.aw_prot    = i_dat_axi_awprot;
assign io_mem_port.aw_size    = i_dat_axi_awsize;
assign io_mem_port.aw_lock    = i_dat_axi_awlock;
assign io_mem_port.aw_cache   = i_dat_axi_awcache;
assign io_mem_port.aw_qos     = i_dat_axi_awqos;
assign io_mem_port.aw_region  = i_dat_axi_awregion;

///// R (      ?  )
assign io_mem_port.r_ready    = i_dat_axi_rready;
assign o_dat_axi_rid          = io_mem_port.r_id;
assign o_dat_axi_rdata        = io_mem_port.r_data;
assign o_dat_axi_rresp        = io_mem_port.r_resp;
assign o_dat_axi_rlast        = io_mem_port.r_last;
assign o_dat_axi_rvalid       = io_mem_port.r_valid;

///// W (��    ?  )
assign io_mem_port.w_data     = i_dat_axi_wdata;
assign io_mem_port.w_strb     = i_dat_axi_wstrb;
assign io_mem_port.w_last     = i_dat_axi_wlast;
assign io_mem_port.w_valid    = i_dat_axi_wvalid;
assign o_dat_axi_wready       = io_mem_port.w_ready;

///// B (��  ??  )
assign io_mem_port.b_ready    = i_dat_axi_bready;
assign o_dat_axi_bid          = io_mem_port.b_id;
assign o_dat_axi_bresp        = io_mem_port.b_resp;
assign o_dat_axi_bvalid       = io_mem_port.b_valid;  

logic [$clog2(Compute_time)-1:0]count_Compute_time;
logic END_COMPUTE;
logic over_Compute;
logic rd_en,master_write_over,reset_Compute,ALU_out_en;
logic conf_empty,can_write,read_all_buffers,w_data_valid_able,write_cs;
logic w_handshake,ar_have,read_en;
logic [1:0] read_cs;
logic [1:0] unused_prot;
logic [2:0] Activate_type,cs,ns,cs_latch;
logic [6:0] Nsize;
logic [9:0] Dsize;

logic [9:0] current_store_addr;
logic [axi_full_addr_width-1:0] next_addr,current_addr;
logic [1+$clog2(1024)-1:0] compute_addr_Y,compute_addr_X,addr_RAM,RAM_read_addr_X,RAM_read_addr_Y;
logic [1024/axi_full_data_width-1:0] wr_en_X,wr_en_Y,wr_en_FIFO;
logic [1024-1:0]rd_data_X,rd_data_Y;
logic [id_width_default-1:0] current_ar_id;
 axi_pkg::size_t current_aw_size,current_ar_size;
 axi_pkg::len_t current_aw_len,current_ar_len;
 axi_pkg::burst_t  current_aw_burst,current_ar_burst;
 logic [axi_full_addr_width-1:0] current_aw_addr,current_ar_addr;
 logic [1024/axi_full_data_width-1:0][axi_full_data_width-1:0] DATA_OUT; 
 logic r_handshake;
 //logic [$clog2(bigest_parallel_cols)-1:0] addr_bias;
 logic get_max_en, sum_exp_en, exp_div_en;
 logic u_comp_en, sigma_comp_en, rms_comp_en, rms_norm_en,LAYER_Normal_en;
 logic silu_en, add_en, mul_en;
 logic aw_addr_change,ar_addr_change;
 logic [axi_full_addr_width-1:0] aw_addr_to_Controller,ar_addr_to_Controller;
 logic [$clog2(1024)-1:0] AXI_RAM_read_addr;
 logic [pipe_line_num-1:0][15:0]ALU_out_data_1,ALU_out_data_2;
 //logic sync_rst;
 logic can_read;
 logic read_compute_done;  
 logic Cache_write_en;
 assign io_mem_port.r_resp = 2'b00;  
 assign r_handshake = io_mem_port.r_valid && io_mem_port.r_ready;
 

AXI_AW_buffer #(
//.idwidth(IDWIDTH),
.idwidth(id_width_default),
.axi_full_addr_width(axi_full_addr_width),
.OUTSTANDIG_WIDTH(OUTSTANDIG_WIDTH)
)AXI_AW_buffer(
    .aclk                  (/*aclk*/clk),
    .rst                  (rst),
    .aw_addr_change(aw_addr_change),
    .aw_addr_to_Controller(aw_addr_to_Controller),
    .w_last     (io_mem_port.w_last),
    .w_valid   (io_mem_port.w_valid),
    .aw_valid             (io_mem_port.aw_valid),
    .aw_id                 (io_mem_port.aw_id),
    .aw_size              (io_mem_port.aw_size),
    .aw_len               (io_mem_port.aw_len),
    .aw_addr              (io_mem_port.aw_addr),
    .aw_burst             (io_mem_port.aw_burst),
    .aw_ready             (io_mem_port.aw_ready),
    .w_ready              (io_mem_port.w_ready),
    .current_aw_size      (current_aw_size),
    .current_aw_len       (current_aw_len),
    .current_aw_addr      (current_aw_addr),
    .current_aw_burst     (current_aw_burst),
    .b_id(io_mem_port.b_id),
    .b_valid(io_mem_port.b_valid),
    .b_ready(io_mem_port.b_ready),
    .b_resp(io_mem_port.b_resp)
);


    AXI_AR_buffer #(
    //.idwidth(IDWIDTH),
    .idwidth(id_width_default),
    .axi_full_addr_width(axi_full_addr_width),     
    .OUTSTANDIG_WIDTH(OUTSTANDIG_WIDTH)                         
    )AXI_AR_buffer (
    .aclk                (/*aclk*/clk),
    .rst                (rst),
    .r_last             (io_mem_port.r_last),
    .r_ready            (io_mem_port.r_ready),
    .r_valid            (io_mem_port.r_valid),
    .ar_id               (io_mem_port.ar_id),
    .ar_valid           (io_mem_port.ar_valid),
    .ar_size            (io_mem_port.ar_size),
    .ar_len             (io_mem_port.ar_len),
    .ar_addr            (io_mem_port.ar_addr),
    .ar_burst           (io_mem_port.ar_burst),
    .ar_have            (ar_have),
    .ar_addr_change(ar_addr_change),
    .ar_addr_to_Controller(ar_addr_to_Controller),
    .ar_ready           (io_mem_port.ar_ready),
    .current_ar_id     (current_ar_id),
    .current_ar_size    (current_ar_size),
    .current_ar_len     (current_ar_len),
    .current_ar_addr    (current_ar_addr),
    .current_ar_burst   (current_ar_burst)
);


AXI_READ_Controller #(
    //.idwidth(IDWIDTH),
    .idwidth(id_width_default),
    .axi_full_data_width(axi_full_data_width),
    .axi_full_addr_width(axi_full_addr_width)
) AXI_READ_Controller (
    .aclk              (/*aclk*/clk),
    .rst              (rst),
    .Computing   (cs == 3'b011),
    .r_ready          (io_mem_port.r_ready),
    .RAM_AXI_RD_DATA_X(rd_data_X),
    .RAM_AXI_RD_DATA_Y(rd_data_Y),
    .ar_have          (ar_have),
    .ar_len           (current_ar_len),
    .burst_type       (current_ar_burst),
    .ar_size          (current_ar_size),
    .ar_addr_change   (ar_addr_change),
    .current_ar_id (current_ar_id),
    .r_id(io_mem_port.r_id),
    .current_ar_addr  (ar_addr_to_Controller),
    .r_last           (io_mem_port.r_last),
    .r_data           (io_mem_port.r_data),
    .r_valid          (io_mem_port.r_valid),
    .read_en          (read_en),
    .RAM_read_addr    (AXI_RAM_read_addr)
);


always_comb begin
wr_en_X = '0;
wr_en_Y = '0;
if((current_addr[$clog2(axi_full_data_width/8)+$clog2(1024/axi_full_data_width)+$clog2(1024)+1:$clog2(axi_full_data_width/8)+$clog2(1024/axi_full_data_width)+$clog2(1024)] 
== 2'b01)&&(io_mem_port.w_ready&&io_mem_port.w_valid)) begin
wr_en_X = wr_en_FIFO;
wr_en_Y = wr_en_FIFO;
end else if((current_addr[$clog2(axi_full_data_width/8)+$clog2(1024/axi_full_data_width)+$clog2(1024)+1:$clog2(axi_full_data_width/8)+$clog2(1024/axi_full_data_width)+$clog2(1024)] 
== 2'b10)&&(io_mem_port.w_ready&&io_mem_port.w_valid)) begin
wr_en_Y = wr_en_FIFO;
end end

always_comb begin
addr_RAM = '0;
if(cs==3'b001) begin
addr_RAM = {1'b0,current_addr[$clog2(axi_full_data_width/8)+$clog2(1024/axi_full_data_width)+$clog2(1024)-1:$clog2(axi_full_data_width/8)+$clog2(1024/axi_full_data_width)]};
end else if(cs==3'b011)begin
addr_RAM = {1'b1,current_store_addr};
end end 

always_ff@(posedge clk) begin
if(rst) begin
RAM_read_addr_Y <= '0;
RAM_read_addr_X <= '0;
end else if(cs==3'b011) begin
RAM_read_addr_Y <= compute_addr_Y;
RAM_read_addr_X <= compute_addr_X;
end else if(ar_have) begin
RAM_read_addr_Y <= AXI_RAM_read_addr;
RAM_read_addr_X <= AXI_RAM_read_addr; 
end else begin
RAM_read_addr_Y <= '0;
RAM_read_addr_X <= '0; 
end end


FIFO_X_Y#(
.Compute_time(64/pipe_line_num),
.axi_full_data_width(axi_full_data_width),
.bigest_parallel_cols(bigest_parallel_cols)
)fifo_x_y_inst (
    .clk(clk),                 
    .rst(rst),                 
    .addr_RAM(addr_RAM),     
    .addr_READ_X(RAM_read_addr_X), 
    .addr_READ_Y(RAM_read_addr_Y),
    .w_strb(io_mem_port.w_strb),
    .wr_data(io_mem_port.w_data),         
    .wr_en_X(wr_en_X),         
    .wr_en_Y(wr_en_Y),      
    .ALU_out_en(ALU_out_en),
    .ALU_out_data_1(ALU_out_data_1),
    .ALU_out_data_2(ALU_out_data_2),   
    .rd_data_X(rd_data_X),     
    .rd_data_Y(rd_data_Y)  
);

datapath #(
.bigest_parallel_cols (bigest_parallel_cols), 
.pipe_line_num (pipe_line_num),               
.Compute_time (Compute_time)                
)datapath(
.clk           (clk),         
.rst           (rst),
.Activate_type(Activate_type),
.parallel_get_max (get_max_en),
.sum_exp(sum_exp_en),
.exp_div_sum_exp(exp_div_en),
.u_compute(u_comp_en),
.Sigma_compute(sigma_comp_en),
.LAYER_Normal(LAYER_Normal_en),
.rms_compute(rms_comp_en),
.Rms_Normal(rms_norm_en),
.parallel_SILU(silu_en),
.parallel_ADD(add_en),
.parallel_MUL(mul_en),
///COMPUTE_CONTROL
.DATA_X(rd_data_X),
.DATA_Y(rd_data_Y),
.rd_en(rd_en),
//.RAM_DATA_OUT(RAM_DATA),
.END_COMPUTE(END_COMPUTE),
.ALU_out_data_1(ALU_out_data_1),
.ALU_out_data_2(ALU_out_data_2)
);
 

ACTIVATE_controller #(
.axi_full_data_width(axi_full_data_width),
.axi_full_addr_width(axi_full_addr_width)
)ACTIVATE_controller(
    .rst(rst),              
    .clk(clk),                 
    .D_size(Dsize),
    .aw_addr_change(aw_addr_change),
    .aw_addr_to_Controller(aw_addr_to_Controller),     
    .burst_type(current_aw_burst),           
    .aw_size(current_aw_size),     
    .Activate_type(Activate_type),    
    .reset_Compute(reset_Compute),
    .master_write_over(master_write_over), 
    .aw_handshake(io_mem_port.aw_ready&&io_mem_port.aw_valid),    
    .w_handshake(io_mem_port.w_ready&&io_mem_port.w_valid),     
    //.r_CFG_handshake(io_cfg_port.r_valid&&io_cfg_port.r_ready),
    .read_compute_done(read_compute_done),
    .read_all_buffers(read_all_buffers),
    .cs(cs),
    .ns(ns),          
    .END_COMPUTE(END_COMPUTE),
    .wr_en_FIFO(wr_en_FIFO),          
    .next_addr(next_addr),              
    .current_addr(current_addr)       
);

COMPUTE_controller#(
.Compute_time(64/pipe_line_num),
.bigest_parallel_cols(bigest_parallel_cols)
)COMPUTE_controller(
.rst(rst),
.clk(clk),
.controller_ns(ns),
.controller_cs(cs),
.END_COMPUTE(END_COMPUTE),
.Activate_type(Activate_type),
.parallel_get_max (get_max_en),
.sum_exp(sum_exp_en),
.exp_div_sum_exp(exp_div_en),
.u_compute(u_comp_en),
.Sigma_compute(sigma_comp_en),
.LAYER_Normal(LAYER_Normal_en),
.rms_compute(rms_comp_en),
.Rms_Normal(rms_norm_en),
.parallel_SILU(silu_en),
.parallel_ADD(add_en),
.parallel_MUL(mul_en),
.rd_en(rd_en),      
.ALU_out_en(ALU_out_en), 
.current_store_addr(current_store_addr),
.current_addr_Y(compute_addr_Y),
.current_addr_X(compute_addr_X)
);


always_ff@(posedge clk) begin
if(rst) current_addr <= '0;
else current_addr <= next_addr;
end
///
always_ff@(posedge clk) begin
if(rst) begin
cs_latch <= '0;
end else if(io_cfg_port.ar_valid&&io_cfg_port.ar_ready)
cs_latch <= cs;
end

always_comb begin
read_compute_done = 0;
if(cs_latch==3'd4) begin
read_compute_done = 1;
end end

 logic CSR_waddr_FIFO_EMPTY;
 logic CSR_waddr_FIFO_FULL;
 logic CSR_raddr_FIFO_EMPTY;
 logic CSR_raddr_FIFO_FULL;
 logic [axi_lite_addr_width -1 :0] CSR_waddr,CSR_waddr_pipe,CSR_raddr,CSR_raddr_pipe;
 assign unused_prot = {^io_cfg_port.ar_prot,^io_cfg_port.aw_prot};
 assign io_cfg_port.b_resp = axi_pkg::RESP_OKAY;//axi_pkg::RESP_OKAY
 assign io_cfg_port.r_resp  = axi_pkg::RESP_OKAY;

 always_ff@(posedge /*aclk*/clk) begin
 CSR_waddr_pipe <= CSR_waddr;
 CSR_raddr_pipe <= CSR_raddr;
 end



 always_ff@(posedge /*aclk*/clk) begin
 if(rst) begin
 io_cfg_port.aw_ready <= 0;
 end else if(io_cfg_port.aw_ready && io_cfg_port.aw_valid)begin
 io_cfg_port.aw_ready <= 0;
 end else if(io_cfg_port.aw_valid && ~CSR_waddr_FIFO_FULL)begin
 io_cfg_port.aw_ready <= 1;
 end else begin
 io_cfg_port.aw_ready <= 0;
 end end
 
 always_ff@(posedge /*aclk*/clk) begin
 if(rst) begin
 io_cfg_port.w_ready <= 0;
 end else if(io_cfg_port.w_ready && io_cfg_port.w_valid)begin
 io_cfg_port.w_ready <= 0;
 end else if(io_cfg_port.w_valid && ~CSR_waddr_FIFO_EMPTY)begin
 io_cfg_port.w_ready <= 1;
 end else begin
 io_cfg_port.w_ready <= 0;
 end end
 
 always_ff@(posedge /*aclk*/clk or posedge rst) begin
 if(rst) begin
 io_cfg_port.ar_ready <= 0;
 end else if(io_cfg_port.ar_ready && io_cfg_port.ar_valid)begin
 io_cfg_port.ar_ready <= 0;
 end else if(io_cfg_port.ar_valid && ~CSR_raddr_FIFO_FULL)begin
 io_cfg_port.ar_ready <= 1;
 end else begin
 io_cfg_port.ar_ready <= 0;
 end end
 
 always_ff@(posedge /*aclk*/clk or posedge rst) begin
 if(rst) begin
 io_cfg_port.r_valid <= 0;
 end else if(io_cfg_port.r_ready && io_cfg_port.r_valid)begin
 io_cfg_port.r_valid <= 0;
 end else if(io_cfg_port.r_ready && ~CSR_raddr_FIFO_EMPTY)begin
 io_cfg_port.r_valid <= 1;
 end else begin
 io_cfg_port.r_valid <= 0;
 end end
 
 always_ff@(posedge /*aclk*/clk or posedge rst) begin
  if(rst) begin
 io_cfg_port.b_valid <= 0;
 end else if(io_cfg_port.b_valid && io_cfg_port.b_ready)begin
 io_cfg_port.b_valid <= 0;
 end else if(io_cfg_port.w_ready && io_cfg_port.w_valid)begin
 io_cfg_port.b_valid <= 1;
 end else begin
 io_cfg_port.b_valid <= io_cfg_port.b_valid;
 end end
 
 buffer_CFG #(
 .DEPTH(4),
 .DWIDTH(axi_lite_addr_width)
 ) CSR_waddr_fifo
 (
 .rst(rst),
 .clk(/*aclk*/clk),    
 .wr_en(io_cfg_port.aw_valid&&io_cfg_port.aw_ready),
 .rd_en(io_cfg_port.w_valid&&io_cfg_port.w_ready), 
 .din(io_cfg_port.aw_addr),
 .dout(CSR_waddr),
 .empty(CSR_waddr_FIFO_EMPTY),  
 .full(CSR_waddr_FIFO_FULL) 
 );
 
  buffer_CFG #(
 .DEPTH(4),
 .DWIDTH(axi_lite_addr_width)
 ) CSR_raddr_fifo
 (
 .rst(rst),
 .clk(/*aclk*/clk),    
 .wr_en(io_cfg_port.ar_valid&&io_cfg_port.ar_ready),
 .rd_en(io_cfg_port.r_valid&&io_cfg_port.r_ready), 
 .din(io_cfg_port.ar_addr),
 .dout(CSR_raddr),
 .empty(CSR_raddr_FIFO_EMPTY),  
 .full(CSR_raddr_FIFO_FULL) 
 );

CSR #(
.axi_lite_addr_width(axi_lite_addr_width),
.axi_lite_data_width(axi_lite_data_width)
)CSR_Config(
    .aclk (/*aclk*/clk),
    .clk                        (clk),
    .rst                        (rst),
    .CSR_bus_read_en            (io_cfg_port.r_valid&&io_cfg_port.r_ready),
    .CSR_bus_write_en           (io_cfg_port.w_valid&&io_cfg_port.w_ready),
    .read_all_buffers           (read_all_buffers),
    .accelerator_cs(cs_latch),
    .reset_Compute (reset_Compute),
    .master_write_over        (master_write_over),
    .CSR_bus_wr_data            (io_cfg_port.w_data),
    .CSR_bus_waddr              (CSR_waddr_pipe),
    .CSR_bus_raddr              (CSR_raddr_pipe),
    .CSR_bus_rd_data            (io_cfg_port.r_data),
    .Activate_type          (Activate_type),
    .Nsize                      (Nsize),
    .Dsize                      (Dsize)
);
endmodule
