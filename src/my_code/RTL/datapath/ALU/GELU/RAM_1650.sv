`timescale 1ns/1ps
module RAM_1650#(
parameter data_width = 16,
parameter addr_width = 9
)
(
    input wire clk,
  //  input wire we,        
    input wire [addr_width-1:0] addr, 
  //  input wire [data_width-1:0] din,  
    output logic [data_width-1:0] dout
);
localparam memory_size = 2**addr_width;
 (* ram_style = "distributed" *)
reg [data_width-1:0] mem [memory_size-1:0];
reg [data_width-1:0] dout_buffered;

initial begin
  $readmemb("mul_1650_lut.mem", mem);   // �����Ƹ�ʽ��ȡ
end
//always @(posedge clk) begin
//    if (we) begin
//       mem[addr] <= din;
//    end
//end
//logic [data_width-1:0] dout_fallthrough1;//,dout_fallthrough2;
//always_ff@(posedge clk) begin
//assign dout_fallthrough1 = 
//dout_fallthrough2 <= dout_fallthrough1;
//end
assign dout =  mem[addr];
endmodule
