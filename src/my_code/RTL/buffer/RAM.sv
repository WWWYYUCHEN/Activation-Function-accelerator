`timescale 1ns/1ps
module RAM_HUGE #(
    parameter DATA_WIDTH = 64,
    parameter ADDR_WIDTH = 12//10 - $clog2(2)   //    ? ??
)(
    input  wire                       clk,
    // �� ? 
    input  wire                       we,
    input  wire [DATA_WIDTH/8-1:0]    we_byte,
    input  wire [ADDR_WIDTH-1:0]      waddr,
    input  wire [DATA_WIDTH-1:0]      din,
    //    ? 
    input  wire [ADDR_WIDTH-1:0]      raddr,
    output logic [DATA_WIDTH-1:0]     dout
);

localparam MEM_DEPTH = 2 ** ADDR_WIDTH;
localparam BYTE_CNT  = DATA_WIDTH / 8;

(* ram_style = "ultra" *)
reg [DATA_WIDTH-1:0] mem [MEM_DEPTH-1:0];
integer i;
always @(posedge clk) begin
    if (we) begin
        for (i = 0; i < BYTE_CNT; i = i + 1) begin
            if (we_byte[i])
                mem[waddr][i*8 +: 8] <= din[i*8 +: 8];
        end
    end
end

logic [DATA_WIDTH-1:0]   dout_buf1,  dout_buf2, dout_buf3; 
//assign dout = dout_buf1;
assign dout = dout_buf3;
always @(posedge clk) begin
    dout_buf1 <= mem[raddr];
    dout_buf2 <= dout_buf1;
    dout_buf3 <= dout_buf2;
end

endmodule