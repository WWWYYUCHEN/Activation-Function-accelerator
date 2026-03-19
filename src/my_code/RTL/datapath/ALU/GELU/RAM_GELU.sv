`timescale 1ns/1ps
module RAM_GELU #(
parameter data_width = 16,
parameter addr_width = 9
)
(
    input wire clk,
    input wire [addr_width-1:0] addr, 
    output logic [data_width-1:0] dout
);
localparam memory_size = 2**addr_width;
(* ram_style = "block" *) // Xilinx ����
reg [data_width-1:0] mem [memory_size-1:0];
reg [data_width-1:0] dout_buffered;
initial begin
   $readmemb("GELU_LUT.mem", mem);   // �����Ƹ�ʽ��ȡ
end
always@(posedge clk) begin
  dout <=  mem[addr];
end
endmodule

