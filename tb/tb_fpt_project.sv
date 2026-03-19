`timescale 1ns/1ps
import axi_pkg::*;
//import Config::*;
import axi_vip_pkg::*;
import axi_vip_0_pkg::*;
import axi_vip_1_pkg::*;
`define base_addr 32'h9000_0000
`define base_addr1 32'h9000_0001
`define base_addr2 32'h9000_0002
`define base_addr3 32'h9000_0003

module tb_fpt_project();
localparam id_width_default = 12;
  //------------------------------------------------------------------
  // 1. ʱ�� / ��λ
  //------------------------------------------------------------------
  reg        clk  = 0;
  reg        aclk  = 0;
  reg        rstn = 0;
  always #5 clk = ~clk;
  always #5 aclk = ~aclk;
  //always_ff@(posedge clk) begin
  //aclk = ~aclk;
  //end;
  //------------------------------------------------------------------
  // 2. AXI VIP master agent
  //------------------------------------------------------------------
  axi_vip_0_mst_t mst_agent;
  axi_vip_1_mst_t ddr_agent;
  logic start;
  integer file;
  //------------------------------------------------------------------
  // 3. DUT �˿ڣ�������ԭ�������������� CSR �ӿڣ�
  //------------------------------------------------------------------
  // ---------- ���� AXI-Lite slave (CSR) ----------
  logic [63:0] cfg_axi_araddr;
  logic [ 2:0] cfg_axi_arprot;
  logic        cfg_axi_arvalid;
  logic        cfg_axi_arready;
  logic [63:0] cfg_axi_rdata;
  logic [ 1:0] cfg_axi_rresp;
  logic        cfg_axi_rvalid;
  logic        cfg_axi_rready;
  logic [63:0] cfg_axi_awaddr;
  logic [ 2:0] cfg_axi_awprot;
  logic        cfg_axi_awvalid;
  logic        cfg_axi_awready;
  logic [63:0] cfg_axi_wdata;
  logic [ 7:0] cfg_axi_wstrb;
  logic        cfg_axi_wvalid;
  logic        cfg_axi_wready;
  logic [ 1:0] cfg_axi_bresp;
  logic        cfg_axi_bvalid;
  logic        cfg_axi_bready;
  // ---------- AR channel ----------
      logic [id_width_default-1:0]    dat_axi_arid;
      logic      [63:0] dat_axi_araddr;
      axi_pkg::prot_t   dat_axi_arprot;
      axi_pkg::burst_t  dat_axi_arburst;
      axi_pkg::len_t    dat_axi_arlen;
      logic             dat_axi_arvalid;
      axi_pkg::size_t   dat_axi_arsize;
      logic             dat_axi_arlock;
      axi_pkg::cache_t  dat_axi_arcache;
      axi_pkg::qos_t    dat_axi_arqos;
      axi_pkg::region_t dat_axi_arregion;
      logic             dat_axi_arready;
    
    // ---------- R channel ----------
      logic [id_width_default-1:0]    dat_axi_rid;
      logic      [axi_full_data_width_default-1:0] dat_axi_rdata;
      axi_pkg::resp_t   dat_axi_rresp;
      logic             dat_axi_rvalid;
      logic             dat_axi_rlast;
      logic             dat_axi_rready;
    
    // ---------- AW channel ----------
      logic [id_width_default-1:0]   dat_axi_awid;
      logic      [63:0] dat_axi_awaddr;
      axi_pkg::prot_t   dat_axi_awprot;
      axi_pkg::burst_t  dat_axi_awburst;
      axi_pkg::len_t    dat_axi_awlen;
      logic             dat_axi_awvalid;
      axi_pkg::size_t   dat_axi_awsize;
      logic             dat_axi_awlock;
      axi_pkg::cache_t  dat_axi_awcache;
      axi_pkg::qos_t    dat_axi_awqos;
      axi_pkg::region_t dat_axi_awregion;
      logic             dat_axi_awready;
    
    // ---------- W channel ----------
      logic      [axi_full_data_width_default-1:0] dat_axi_wdata;
      logic      [axi_full_data_width_default/8-1:0]  dat_axi_wstrb;
      logic             dat_axi_wlast;
      logic             dat_axi_wvalid;
      logic             dat_axi_wready;
    
    // ---------- B channel ----------
      logic [id_width_default-1:0]    dat_axi_bid;
      axi_pkg::resp_t   dat_axi_bresp;
      logic             dat_axi_bvalid;
      logic             dat_axi_bready;


  // ---------- ���� DUT I/O ----------
  // AXI Burst ����
  localparam bit [1:0] AXI_BURST_INCR = 2'b01;
  localparam bit [1:0] AXI_BURST_WRAP = 2'b10;
  localparam bit [1:0] AXI_BURST_FIXED = 2'b00;
  

  // ---------- GEMM ���� ----------
  Activate_slave DUT (
    .clk(clk),
    .aclk(aclk),
    .rst_n(rstn),         
    // CSR AXI-Lite
    .i_cfg_axi_araddr (cfg_axi_araddr ),
    .i_cfg_axi_arprot (cfg_axi_arprot ),
    .i_cfg_axi_arvalid(cfg_axi_arvalid),
    .o_cfg_axi_arready(cfg_axi_arready),
    .o_cfg_axi_rdata  (cfg_axi_rdata  ),
    .o_cfg_axi_rresp  (cfg_axi_rresp  ),
    .o_cfg_axi_rvalid (cfg_axi_rvalid ),
    .i_cfg_axi_rready (cfg_axi_rready ),
    .i_cfg_axi_awaddr (cfg_axi_awaddr ),
    .i_cfg_axi_awprot (cfg_axi_awprot ),
    .i_cfg_axi_awvalid(cfg_axi_awvalid),
    .o_cfg_axi_awready(cfg_axi_awready),
    .i_cfg_axi_wdata  (cfg_axi_wdata  ),
    .i_cfg_axi_wstrb  (cfg_axi_wstrb  ),
    .i_cfg_axi_wvalid (cfg_axi_wvalid ),
    .o_cfg_axi_wready (cfg_axi_wready ),
    .o_cfg_axi_bresp  (cfg_axi_bresp  ),
    .o_cfg_axi_bvalid (cfg_axi_bvalid ),
    .i_cfg_axi_bready (cfg_axi_bready ),
             .i_dat_axi_arid    ( dat_axi_arid    ), // 2-bit
             .i_dat_axi_araddr  ( dat_axi_araddr  ), // 32-bit
             .i_dat_axi_arprot  ( dat_axi_arprot  ), // axi_pkg::prot_t
             .i_dat_axi_arburst ( dat_axi_arburst ), // axi_pkg::burst_t
             .i_dat_axi_arlen   ( dat_axi_arlen   ), // axi_pkg::len_t
             .i_dat_axi_arvalid ( dat_axi_arvalid ),
             .i_dat_axi_arsize  ( dat_axi_arsize  ), // axi_pkg::size_t
             .i_dat_axi_arlock  ( dat_axi_arlock  ),
             .i_dat_axi_arcache ( dat_axi_arcache ), // axi_pkg::cache_t
             .i_dat_axi_arqos   ( dat_axi_arqos   ), // axi_pkg::qos_t
             .i_dat_axi_arregion( dat_axi_arregion), // axi_pkg::region_t
             .o_dat_axi_arready ( dat_axi_arready ),
    
             //---- Read Data Channel ----
             .o_dat_axi_rid     ( dat_axi_rid     ), // 2-bit
             .o_dat_axi_rdata   ( dat_axi_rdata   ), // 128-bit
             .o_dat_axi_rresp   ( dat_axi_rresp   ), // axi_pkg::resp_t
             .o_dat_axi_rvalid  ( dat_axi_rvalid  ),
             .o_dat_axi_rlast   ( dat_axi_rlast   ),
             .i_dat_axi_rready  ( dat_axi_rready  ),
    
             //---- Write Address Channel ----
             .i_dat_axi_awid    ( dat_axi_awid    ), // 2-bit
             .i_dat_axi_awaddr  ( dat_axi_awaddr  ), // 32-bit
             .i_dat_axi_awprot  ( dat_axi_awprot  ), // axi_pkg::prot_t
             .i_dat_axi_awburst ( dat_axi_awburst ), // axi_pkg::burst_t
             .i_dat_axi_awlen   ( dat_axi_awlen   ), // axi_pkg::len_t
             .i_dat_axi_awvalid ( dat_axi_awvalid ),
             .i_dat_axi_awsize  ( dat_axi_awsize  ), // axi_pkg::size_t
             .i_dat_axi_awlock  ( dat_axi_awlock  ),
             .i_dat_axi_awcache ( dat_axi_awcache ), // axi_pkg::cache_t
             .i_dat_axi_awqos   ( dat_axi_awqos   ), // axi_pkg::qos_t
             .i_dat_axi_awregion( dat_axi_awregion), // axi_pkg::region_t
             .o_dat_axi_awready ( dat_axi_awready ),
    
             //---- Write Data Channel ----
             .i_dat_axi_wdata   ( dat_axi_wdata   ), // 128-bit
             .i_dat_axi_wstrb   ( dat_axi_wstrb   ), // 16-bit
             .i_dat_axi_wlast   ( dat_axi_wlast   ),
             .i_dat_axi_wvalid  ( dat_axi_wvalid  ),
             .o_dat_axi_wready  ( dat_axi_wready  ),
    
             //---- Write Response Channel ----
             .o_dat_axi_bid     ( dat_axi_bid     ), // 2-bit
             .o_dat_axi_bresp   ( dat_axi_bresp   ), // axi_pkg::resp_t
             .o_dat_axi_bvalid  ( dat_axi_bvalid  ),
             .i_dat_axi_bready  ( dat_axi_bready  )
  );

  //------------------------------------------------------------------
  // 4. VIP ����
  //------------------------------------------------------------------
  axi_vip_0 axi_CSR (
    .aclk    (aclk),
    .aresetn (rstn),
    .m_axi_awaddr (cfg_axi_awaddr ),
    .m_axi_awprot (cfg_axi_awprot ),
    .m_axi_awvalid(cfg_axi_awvalid),
    .m_axi_awready(cfg_axi_awready),
    .m_axi_wdata  (cfg_axi_wdata  ),
    .m_axi_wstrb  (cfg_axi_wstrb  ),
    .m_axi_wvalid (cfg_axi_wvalid ),
    .m_axi_wready (cfg_axi_wready ),
    .m_axi_bresp  (cfg_axi_bresp  ),
    .m_axi_bvalid (cfg_axi_bvalid ),
    .m_axi_bready (cfg_axi_bready ),
    .m_axi_araddr (cfg_axi_araddr ),
    .m_axi_arprot (cfg_axi_arprot ),
    .m_axi_arvalid(cfg_axi_arvalid),
    .m_axi_arready(cfg_axi_arready),
    .m_axi_rdata  (cfg_axi_rdata  ),
    .m_axi_rresp  (cfg_axi_rresp  ),
    .m_axi_rvalid (cfg_axi_rvalid ),
    .m_axi_rready (cfg_axi_rready )
  );
  
  axi_vip_1 axi_DDR (
          .aclk        ( aclk ),
          .aresetn     ( rstn ),
          // ---------- Write Address ----------
          //.m_axi_awid    ( dat_axi_awid    ), // 2-bit
          .m_axi_awaddr  ( dat_axi_awaddr  ), // 32-bit
          .m_axi_awlen   ( dat_axi_awlen   ), // 8-bit
          .m_axi_awsize  ( dat_axi_awsize  ), // 3-bit
          .m_axi_awburst ( dat_axi_awburst ), // 2-bit
          .m_axi_awcache ( dat_axi_awcache ), // 4-bit
          .m_axi_awprot  ( dat_axi_awprot  ), // 3-bit
          .m_axi_awregion( dat_axi_awregion), // 4-bit
          .m_axi_awqos   ( dat_axi_awqos   ), // 4-bit
          .m_axi_awvalid ( dat_axi_awvalid ),
          .m_axi_awready ( dat_axi_awready ),
          .m_axi_awlock(dat_axi_awlock),
          //m ---------- Write Data ----------
          .m_axi_wdata   ( dat_axi_wdata   ), // 128-bit
          .m_axi_wstrb   ( dat_axi_wstrb   ), // 16-bit
          .m_axi_wlast   ( dat_axi_wlast   ),
          .m_axi_wvalid  ( dat_axi_wvalid  ),
          .m_axi_wready  ( dat_axi_wready  ),
          //m ---------- Write Response ----------
          //m_axi_bid     ( dat_axi_bid     ), // 2-bit
          .m_axi_bresp   ( dat_axi_bresp   ), // 2-bit
          .m_axi_bvalid  ( dat_axi_bvalid  ),
          .m_axi_bready  ( dat_axi_bready  ),
          //m ---------- Read Address ----------
          //m.s_axi_arid    ( dat_axi_arid    ), // 2-bit
          
          .m_axi_araddr  ( dat_axi_araddr  ), // 32-bit
          .m_axi_arlen   ( dat_axi_arlen   ), // 8-bit
          .m_axi_arsize  ( dat_axi_arsize  ), // 3-bit
          .m_axi_arburst ( dat_axi_arburst ), // 2-bit
          .m_axi_arcache ( dat_axi_arcache ), // 4-bit
          .m_axi_arprot  ( dat_axi_arprot  ), // 3-bit
          .m_axi_arregion( dat_axi_arregion), // 4-bit
          .m_axi_arqos   ( dat_axi_arqos   ), // 4-bit
          .m_axi_arvalid ( dat_axi_arvalid ),
          .m_axi_arready ( dat_axi_arready ),
          .m_axi_arlock(dat_axi_arlock),
          //m ---------- Read Data ----------
          //m.s_axi_rid     ( dat_axi_rid     ), // 2-bit
          .m_axi_rdata   ( dat_axi_rdata   ), // 128-bit
          .m_axi_rresp   ( dat_axi_rresp   ), // 2-bit
          .m_axi_rlast   ( dat_axi_rlast   ),
          .m_axi_rvalid  ( dat_axi_rvalid  ),
          .m_axi_rready  ( dat_axi_rready  )
      );
 
  localparam int K = 16;
  localparam int N = 16;
  logic [2:0] mode_compute;
  localparam logic [31:0] Tile_A_Address = 32'h0000_0000;
  localparam logic [31:0] Tile_B_Address = 32'h0010_0000;
  localparam logic [31:0] Tile_C_Address = 32'h0020_0000;

  localparam logic [31:0] Nsize   = 64;
  localparam logic [31:0] Dsize = 768;
  localparam logic [31:0] Activate_type = 3;/// 001MUL   010ADD  011softmax  100LayerNorm  101RMSNorm  110SiLU  111GELU
  logic [63:0]data_cs;
  logic resp_cs;

      int         fda,fdb,fdc;
      logic [31:0]  addr_A,addr_B,addr_C;
      int         i;
      integer n1,n2,n3;
  //------------------------------------------------------------------
  // 6. ��������
  //------------------------------------------------------------------
  reg [31:0] addr, data;
  reg [2:0]  prot = 3'b000;
  reg [3:0]  strb = 4'b1111;
  logic [5:0] data_length;
  axi_vip_pkg::xil_axi_burst_t   burst ;//= axi_vip_pkg::XIL_AXI_BURST_TYPE_INCR;
  logic [7:0] len;
  axi_vip_pkg::xil_axi_size_t   size;
  axi_vip_pkg::xil_axi_lock_t   lock;
  logic [1:0] resp;logic ar_u,r_u;
  logic en;
  int  count_read,count_write,count;
  int  en1,en2,addr_a,addr_b,addr_c,en3; 
 reg [127:0][31:0]data_queue; 
 reg [191:0][3:0][63:0][15:0] data_queue1;
 reg [191:0][127:0][31:0]rdata_queue; 

  logic [31:0]count_latency ;
  logic e;
 initial begin
  count_latency = 0;
  e = 0;
  forever @(posedge clk) begin
  if(cfg_axi_wvalid&&cfg_axi_wready) begin
  @(posedge clk)
  @(posedge clk)
  @(posedge clk)
  count_latency = count_latency + 1;
 end else if(cfg_axi_rdata == {62'd0,2'b10}&& (e==0) ) begin
  count_latency = count_latency + 1;
  $display("total_latency: %d",count_latency);
  count_latency = 0;
  e = 1;
 end else if(count_latency != 0) begin
  count_latency = count_latency + 1;
 end end
 end
  
 initial begin
  rstn = 0;
  repeat(20) @(posedge clk);
  rstn = 1;  
  // ---------- ���������� VIP ----------\
  mst_agent = new("mst", tb_fpt_project.axi_CSR.inst.IF);
  mst_agent.start_master();
  ddr_agent = new("ddr_agent", tb_fpt_project.axi_DDR.inst.IF);
  ddr_agent.start_master(); 
  
  for(i=0;i<192;i++) begin
  for(int j=0;j<4;j++) begin
  for(int k=0;k<64;k++) begin
  data_queue1[i][j][k][15:0] = 16'h3f80 + k + j;
  end
  end
  end
  
  for(i=0;i<128;i++) begin
  if(i<64) begin
  data_queue[i][15:0] = 16'h4000;
  data_queue[i][31:16] = 16'h4000;
  end else begin
  data_queue[i][15:0] = 16'h4000;
  data_queue[i][31:16] = 16'h4000;
  end
  end
  
  for(i=0;i <48 * 4;i++) begin
  addr = `base_addr + 0 +i*128*32/8 +{2'b01,{{$clog2(axi_full_data_width_default/8)+$clog2(1024/axi_full_data_width_default)+$clog2(1024)}{1'b0}}};
  burst = axi_vip_pkg::XIL_AXI_BURST_TYPE_INCR;
  len = 8'd127;
  lock = axi_vip_pkg::XIL_AXI_ALOCK_NOLOCK ;
  size = axi_vip_pkg::XIL_AXI_SIZE_4BYTE;
  resp = RESP_OKAY;
  ddr_agent.AXI4_WRITE_BURST(
    .awuser(1'b0),
    .wuser(1'b0),
    .addr(addr),        // ��ʼ��ַ
    .burst(burst), // ͻ�����ͣ�INCR, WRAP, FIXED
    .len(len),          // ͻ�����ȣ��������-1��
    .size(size),        // ÿ�δ�����ֽ�����2^size��
    .id(0),
    .lock(lock),
    .cache(4'b0000),
    .prot     ( 3'b000 ),// �Ϸ�ö��
    .region   ( 4'h0 ),
    .qos      ( 4'h0 ),
    .resp     ( resp ),                       // �����Ӧ
    .data(data_queue1[i]) // ���ݶ���
); 
end
  /* for(i=0;i<128;i++) begin
  data_queue[i][15:0] = 16'h4000;
  data_queue[i][31:16] = 16'h4000;
  end*/
  /*
  for(i=0;i <48*4;i++) begin
  addr = `base_addr + i*128*32/8 +{2'b10,{{$clog2(axi_full_data_width_default/8)+$clog2(1024/axi_full_data_width_default)+$clog2(1024)}{1'b0}}};
  burst = axi_vip_pkg::XIL_AXI_BURST_TYPE_INCR;
  len = 8'd127;
  lock = axi_vip_pkg::XIL_AXI_ALOCK_NOLOCK ;
  size = axi_vip_pkg::XIL_AXI_SIZE_4BYTE;
  resp = RESP_OKAY;
  ddr_agent.AXI4_WRITE_BURST(
    .awuser(1'b0),
    .wuser(1'b0),
    .addr(addr),        // ��ʼ��ַ
    .burst(burst), // ͻ�����ͣ�INCR, WRAP, FIXED
    .len(len),          // ͻ�����ȣ��������-1��
    .size(size),        // ÿ�δ�����ֽ�����2^size��
    .id(0),
    .lock(lock),
    .cache(4'b0000),
    .prot     ( 3'b000 ),// �Ϸ�ö��
    .region   ( 4'h0 ),
    .qos      ( 4'h0 ),
    .resp     ( resp ),                       // �����Ӧ
    .data(data_queue) // ���ݶ���
); 
end */
  
  // GEMM_DIM
  addr = `base_addr + 8;
  data = Nsize | (Dsize << 7) | ( Activate_type<< 17)|(1<<20);
  mst_agent.AXI4LITE_WRITE_BURST(addr, prot, data, strb);
  addr = `base_addr + 0;
  data = 1;
  mst_agent.AXI4LITE_WRITE_BURST(addr, prot, data, strb);
  data_cs = '0;
  
  forever begin
  if(data_cs != {62'd0,2'b10}) begin
  addr = `base_addr + 0;
  mst_agent.AXI4LITE_READ_BURST(addr, prot, data_cs, resp_cs);
  end
  else begin
  en = 0;
  if(data_cs=={62'b0, 2'b10}||en) begin
  en = 1;
  for(i=0;i <48 * 4;i++) begin
  ar_u = 1'b0;
  r_u = 1'b0;
  addr = `base_addr +0+ i*128*32/8 +{1'b1,{{$clog2(axi_full_data_width_default/8)+$clog2(1024/axi_full_data_width_default)+$clog2(1024)}{1'b0}}};
  burst = axi_vip_pkg::XIL_AXI_BURST_TYPE_INCR;
  len = 8'd127;
  lock = axi_vip_pkg::XIL_AXI_ALOCK_NOLOCK ;
  size = axi_vip_pkg::XIL_AXI_SIZE_4BYTE;
  resp = RESP_OKAY;
  ddr_agent.AXI4_READ_BURST(
    .aruser (ar_u),
    .ruser  (r_u),                      // ���������Ҫ�ɶ�
    .addr   (addr),
    .burst  (burst),
    .len    (len),                // 128 ��
    .size   (size), // 128 bit
    .id     (0),
    .lock   (lock),
    .cache  (4'b0000),
    .prot   (3'b000),
    .region (4'h0),
    .qos    (4'h0),
    .resp   (resp),                  // ���
    .data   (rdata_queue[i])            // 128 �� 128-bit ����
);
  end end end
  end
  
end
endmodule

