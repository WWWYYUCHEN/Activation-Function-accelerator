`timescale 1ns/1ps
import axi_pkg::*; 
import Config_pkg::*;
module AXI_READ_Controller#(
//parameter idwidth = id_width_default,
parameter idwidth = 12,
parameter axi_full_data_width = axi_full_data_width_default,
parameter axi_full_addr_width = axi_full_addr_width_default
)(
input logic aclk,
input logic rst,
input logic r_ready,
input logic Computing,
input logic [1024/axi_full_data_width-1:0][axi_full_data_width/8-1:0][7:0]
RAM_AXI_RD_DATA_X,
RAM_AXI_RD_DATA_Y,
input logic ar_have,
input axi_pkg::len_t ar_len,
input axi_pkg::burst_t burst_type,
input axi_pkg::size_t ar_size,
input logic ar_addr_change,
input logic[axi_full_addr_width-1:0]current_ar_addr,
input logic [idwidth-1:0]current_ar_id,
output logic [idwidth-1:0]r_id,
output logic r_last,
output logic [axi_full_data_width/8-1:0][7:0] r_data, 
output logic r_valid,
output logic read_en,
output logic [9:0] RAM_read_addr
    );
logic [axi_full_data_width/8-1:0][7:0] r_data_pre;
logic [1024/axi_full_data_width-1:0][axi_full_data_width/8-1:0][7:0]
RAM_DATA_buffer,
RAM_AXI_RD_DATA_X_buffer,
RAM_AXI_RD_DATA_Y_buffer;
logic r_valid_pre,r_valid_pre1,r_valid_pre2,r_valid_pre3;
logic [idwidth-1:0]r_id_pre,r_id_pre1,r_id_pre2,r_id_pre3;
logic can_read;
logic [axi_full_data_width/8-1:0] mask,mask_buffer;
logic r_handshake;
logic [7:0] axi_count_r;  
logic [axi_full_addr_width-1:0] current_read_addr,current_read_addr_p1;
logic [7:0] transfer_bytes,transfer_bytes_burst;
logic [$clog2(axi_full_data_width/8)-1:0] RAM_byte_choose;
logic [$clog2(1024/axi_full_data_width)-1:0] RAM_cols_choose;
logic [$clog2(1024):0] re_Addr;
assign read_en = (re_Addr[10] == 1'b0);
assign RAM_read_addr = re_Addr[9:0]/*current_read_addr[$clog2(axi_full_data_width/8)+$clog2(1024/axi_full_data_width)+$clog2(1024)-1:
$clog2(axi_full_data_width/8)+$clog2(1024/axi_full_data_width)]*/;

assign RAM_byte_choose = current_read_addr[$clog2(axi_full_data_width/8)-1:0];
assign RAM_cols_choose = current_read_addr_p1[$clog2(axi_full_data_width/8)+$clog2(1024/axi_full_data_width)-1:$clog2(axi_full_data_width/8)];
assign r_handshake = r_ready&&r_valid;
 axi_arsize_translator #(
 .AXI_DATA_WIDTH(axi_full_data_width)
)axi_arsize_translator(
 .ar_size(ar_size),
 .transfer_bytes(transfer_bytes)
);

assign transfer_bytes_burst = (burst_type==BURST_INCR)?transfer_bytes:'0;

assign mask = (~({{(axi_full_data_width/8){1'b1}}}<<(transfer_bytes)))<<RAM_byte_choose;

always_ff@(posedge aclk) begin
mask_buffer <= mask;
current_read_addr_p1 <= current_read_addr;
//RAM_DATA_buffer <= RAM_DATA;
RAM_AXI_RD_DATA_X_buffer <= RAM_AXI_RD_DATA_X;
RAM_AXI_RD_DATA_Y_buffer <= RAM_AXI_RD_DATA_Y;
end
  always_ff@(posedge aclk or posedge rst) begin
  if(rst) begin
  axi_count_r <= '0;
  end else if((axi_count_r==ar_len)&&r_handshake) begin
  axi_count_r <= '0;
  end else if(r_handshake) begin 
  axi_count_r <= axi_count_r + 1;
  end end

always_comb begin
if(rst) begin
r_last = 0;
end else if((axi_count_r == ar_len) && r_valid) begin
r_last = 1;
end else begin
r_last = 0;
end end

always_ff@(posedge aclk) begin
if(rst) begin
can_read <= '0;
current_read_addr <= '0;
end else if(ar_addr_change) begin
current_read_addr <=  current_ar_addr;
can_read <= 1;
end else if(r_last && r_ready) begin
current_read_addr <=  current_read_addr + transfer_bytes_burst;
can_read <= 0;
end else if(r_valid && r_ready) begin
current_read_addr <=  current_read_addr + transfer_bytes_burst;
end else if(can_read)current_read_addr <= current_read_addr;
else if(~ar_have) current_read_addr <= '0;
//else if(can_read)current_read_addr <= current_read_addr;
end
integer i;

Address_re_explanation Address_re_explanation
(
.addr_input(current_read_addr
[(($clog2(axi_full_data_width/8)+$clog2(1024/axi_full_data_width)) + $clog2(1024))
:($clog2(axi_full_data_width/8)+$clog2(1024/axi_full_data_width))]),
.addr_output(re_Addr)
);
   always_comb begin
   if(r_valid_pre2&& (~re_Addr[$clog2(1024)])   /*current_read_addr[$clog2(axi_full_data_width/8)+$clog2(1024/axi_full_data_width)+$clog2(1024)+1:$clog2(axi_full_data_width/8)+$clog2(1024/axi_full_data_width)+$clog2(1024)]==2'b01*/) begin
   for(i=0;i<axi_full_data_width/8;i++)
   r_data_pre[i] = RAM_AXI_RD_DATA_X_buffer[RAM_cols_choose][i]&{8{mask_buffer[i]}} ;
   end 
   else if(r_valid_pre2&& re_Addr[$clog2(1024)]   /*current_read_addr[$clog2(axi_full_data_width/8)+$clog2(1024/axi_full_data_width)+$clog2(1024)+1:$clog2(axi_full_data_width/8)+$clog2(1024/axi_full_data_width)+$clog2(1024)]==2'b10*/) begin
   for(i=0;i<axi_full_data_width/8;i++)
   r_data_pre[i] = RAM_AXI_RD_DATA_Y_buffer[RAM_cols_choose][i]&{8{mask_buffer[i]}} ;
   end
   /*else if(r_valid_pre2&&current_read_addr[$clog2(axi_full_data_width/8)+$clog2(1024/axi_full_data_width)+$clog2(1024)+1:$clog2(axi_full_data_width/8)+$clog2(1024/axi_full_data_width)+$clog2(1024)]==2'b11) begin
   for(i=0;i<axi_full_data_width/8;i++)
   r_data_pre[i] = RAM_DATA_buffer[RAM_cols_choose][i]&{8{mask_buffer[i]}} ;
   end*/
   else begin
   r_data_pre = '0;
   end end
   
   always_ff@(posedge aclk) begin
   if(r_valid && r_ready)
   r_data <= '0;
   else if(r_valid_pre3)
   r_data <= r_data_pre;
   else r_data <= '0;
   end
   
   always_ff@(posedge aclk or posedge rst) begin
   if(rst) begin
   r_id_pre <= '0;
   r_id_pre1 <= '0;
   r_id_pre2 <= '0;
   r_id_pre3 <= '0;
   r_valid_pre <= 0;
   r_valid_pre1<= 0;
   r_valid_pre2<= 0;
   r_valid_pre3 <= 0;
   r_id <= '0;    
   r_valid <= 0; 
    //r_last <= 0;
   end else if(r_handshake||Computing) begin
   r_id_pre <= '0;
   r_id_pre1 <= '0;
   r_id_pre2 <= '0;
   r_id_pre3 <= '0;
   r_valid_pre <= 0;
   r_valid_pre1<= 0;
   r_valid_pre2<= 0;
   r_valid_pre3 <= 0;
   r_valid <= 0;
   r_id <= 0;
   end else if(can_read&&ar_have)begin
   r_id_pre <= current_ar_id;
   r_id_pre1 <= r_id_pre;
   r_id_pre2 <= r_id_pre1;
   r_id_pre3 <= r_id_pre2;
   r_valid_pre <= 1;
   r_valid_pre1<= r_valid_pre;
   r_valid_pre2<= r_valid_pre1;
   r_valid_pre3 <= r_valid_pre2;
   r_valid <= r_valid_pre3;
   r_id <= r_id_pre3;

   end else begin
   r_id_pre <= '0;
   r_valid_pre <= 0;                            
   end 
   end
endmodule
