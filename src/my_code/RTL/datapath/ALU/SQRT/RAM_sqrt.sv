`timescale 1ns/1ps
module RAM_sqrt #(
parameter data_width = 9,
parameter addr_width = 11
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
    $readmemb("SQRT_TABLE.mem", mem);   // �����Ƹ�ʽ��
end
//logic [data_width-1:0] dout_fallthrough;
//assign dout_fallthrough = mem[addr];
//assign dout =  mem[addr];
always@(posedge clk) begin
  dout <=  mem[addr];
end
endmodule

