`timescale 1ns/1ps
module axi_arsize_translator#(
parameter AXI_DATA_WIDTH = 64
)(
    input logic [2:0] ar_size,
    output logic [7:0] transfer_bytes
);

localparam DATA_BYTES = AXI_DATA_WIDTH / 8;
reg [7:0] bytes_lut [0:7];
integer i;

initial begin
    for (i = 0; i < 8; i = i + 1) begin
        bytes_lut[i] = 1 << i;  // 2^i
    end
end
logic  [7:0] theoretical_bytes;
assign  theoretical_bytes = bytes_lut[ar_size];
assign  transfer_bytes = theoretical_bytes;
endmodule
