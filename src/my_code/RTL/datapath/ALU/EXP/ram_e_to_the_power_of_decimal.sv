`timescale 1ns/1ps
module ram_e_to_the_power_of_decimal#(
parameter data_width = 9,
parameter addr_width = 11
)(
    input wire clk,
    input wire [addr_width-1:0] addr, 
    output logic [data_width-1:0] dout
);
localparam memory_size = 2**addr_width;
(* ram_style = "block" *) // Xilinx ����
reg [data_width-1:0] mem [memory_size-1:0];
initial begin
    $readmemb("EXP_FRAC.mem", mem);   // �����Ƹ�ʽ��ȡ
end
// [data_width-1:0] dout_fallthrough;
always @(posedge clk) begin
        dout = mem[addr];
end
endmodule