package Config_pkg;
import axi_pkg::*;
parameter base_addr_1 = 32'h9000_0001;
parameter base_addr_2 = 32'h9000_0002;
parameter base_addr_3 = 32'h9000_0003;
parameter bigest_parallel_cols = 2;
parameter BITWIDTH = 16;
parameter pipe_line_num = 64;
parameter Compute_time = 64/pipe_line_num;
`define base_addr 32'h9000_0000
endpackage : Config_pkg
