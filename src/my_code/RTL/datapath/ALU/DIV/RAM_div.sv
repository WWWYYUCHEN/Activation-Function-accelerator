`timescale 1ns/1ps
module RAM_div1 #(
    parameter data_width = 16,
    parameter addr_width = 10
)
(
    input  wire                  clk,
    
    // 端口 A
    input  wire [addr_width-1:0] addr_a,
    output logic [data_width-1:0] dout_a
);

    localparam memory_size = 2**addr_width;
    
    (* ram_style = "block" *) // Xilinx 块 RAM 风格
    reg [data_width-1:0] mem [memory_size-1:0];
    
    // 初始化内存
    initial begin
       $readmemb("DIV_TABLE.mem", mem);
    end
    
    // 端口 A 读取逻辑
    always @(posedge clk) begin
        dout_a <= mem[addr_a];
    end
   

endmodule