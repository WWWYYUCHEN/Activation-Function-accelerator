`timescale 1ns/1ps
module RAM_EXP #(
parameter data_width = 19,
parameter addr_width = 7
)
(
    input wire clk,
   // input wire we,        
    input wire [addr_width-1:0] addr, 
   // input wire [data_width-1:0] din,  
    output logic [data_width-1:0] dout
);
localparam memory_size = 2**addr_width;
   (* ram_style = "distributed" *)
reg [data_width-1:0] mem [memory_size-1:0];
//reg [data_width-1:0] dout_buffered;

initial begin
    $readmemb("LOG2E_TABLE.mem", mem);   // �����Ƹ�ʽ��ȡ
end
//always @(posedge clk) begin
  //  if (we) begin
  //     mem[addr] <= din;
   // end
//end
logic [data_width-1:0] dout_fallthrough;
//always_ff@(posedge clk) begin
assign dout_fallthrough = mem[addr];
//end
assign dout =  dout_fallthrough;

endmodule
