`timescale 1ns/1ps
import axi_pkg::*;
import Config_pkg::*;
module datapath#(
parameter bigest_parallel_cols = bigest_parallel_cols,
parameter pipe_line_num = pipe_line_num,
parameter Compute_time = Compute_time
)(
 input logic clk,
 input logic rst,
 input logic [2:0] Activate_type,
 input logic [bigest_parallel_cols-1:0][pipe_line_num-1:0][15:0] DATA_X,
 input logic [bigest_parallel_cols-1:0][pipe_line_num-1:0][15:0] DATA_Y,
 input logic rd_en,
///SOFTMAX
input logic parallel_get_max,        
input logic sum_exp,                 
input logic exp_div_sum_exp,         
///LAYERNORM                                   
input logic u_compute,               
input logic Sigma_compute,      
input logic LAYER_Normal,    
///RMSNORMAL                                  
input logic rms_compute,             
input logic Rms_Normal,              
///SILU                                   
input logic parallel_SILU,           
///ADD                                   
input logic parallel_ADD,
///MUL            
input logic parallel_MUL,             
(*MAX_FANOUT=40*) input logic END_COMPUTE,
output logic [pipe_line_num-1:0][15:0] ALU_out_data_2,
output logic [pipe_line_num-1:0][15:0] ALU_out_data_1
     );
  (*MAX_FANOUT=20*) logic gelu_sign,gelu_sign_buffer;
  (*MAX_FANOUT=50*) logic zero;
  logic Sigma_compute_buffer;
  logic [pipe_line_num-1:0] latch;
  logic rd_en_buffer,rd_en_buffer_1;
  logic [pipe_line_num-1:0][15:0] DATA_X_buffer,DATA_Y_buffer;
  logic [31:0] eps,eps_buffer;
  (*MAX_FANOUT=20*) logic [3:0] command_pre;
  (*MAX_FANOUT=20*) logic [pipe_line_num:0][3:0]command;
  logic comm;
  (*MAX_FANOUT=60*) logic [pipe_line_num-1:0][20:0] command_4;
  logic sum_command;
  (*MAX_FANOUT=20*) logic [pipe_line_num-1:0][26:0] sum_command_buffer;
assign comm = (command[pipe_line_num] == 4'd4 ||command[pipe_line_num] == 4'd6 
||command[pipe_line_num] == 4'd8);
assign sum_command = (command[pipe_line_num]==4'd9);
always_ff@(posedge clk) begin
gelu_sign_buffer <= gelu_sign;
zero <= (command_pre == 0);
Sigma_compute_buffer <= Sigma_compute;
for(int k=0;k<pipe_line_num;k++) begin 
if(rst) begin
latch[k] <= 0;
end else if(Sigma_compute_buffer) begin
latch[k] <= 1;
end else if(END_COMPUTE) begin
latch[k] <= 0;
end
sum_command_buffer[k][0]  <=sum_command;  
for(int j=0;j<26;j++) begin
sum_command_buffer[k][j+1]  <=sum_command_buffer[k][j];
end
command_4[k][0]  <=comm;
for(int j=0;j<20;j++) begin
command_4[k][j+1]  <=command_4[k][j];
end end end

always_comb begin
gelu_sign = 0;
if(Activate_type==3'd7) begin
gelu_sign = 1;
end end


always_comb begin
eps = 0;
if(command[0] == 4'd6) eps = 0;
else if(Activate_type==3'd4) eps = {16'h3a83,16'd0};
else if(Activate_type==3'd5) eps = {16'h3952,16'd0};
end

always_ff@(posedge clk) begin
eps_buffer <= eps;
end

always_ff @(posedge clk) begin
if(zero) begin
command <= '0;
end else if(rd_en_buffer_1) begin
for(int k=0;k<pipe_line_num+1;k++) begin
command[k] <= command_pre;
end end end

  integer m,n;
  always_ff@(posedge clk or posedge rst) begin
  if(rst) begin
  rd_en_buffer_1 <= 0;
  DATA_X_buffer <= '0;
  DATA_Y_buffer <= '0;
  rd_en_buffer <= 0;
  end
  else begin
  rd_en_buffer_1 <= rd_en;
  rd_en_buffer <= rd_en_buffer_1;      
  DATA_X_buffer <= DATA_X;
  DATA_Y_buffer <= DATA_Y;
  end end
  genvar i,j;  
  for(i=0;i<pipe_line_num;i++)  begin 
    ALU ALU(
    .clk(clk),
    .rst(rst),
    .eps(eps_buffer),
    .gelu_sign(gelu_sign_buffer),
    .latch(latch[i]),
    .command(command[i]),
    .command_4(command_4[i]),
    .sum_command_buffer(sum_command_buffer[i]),
    .DATA_X(DATA_X_buffer[i]),
    .DATA_Y(DATA_Y_buffer[i]),
    .data_out(ALU_out_data_1[i]),
    .data_out1(ALU_out_data_2[i])
    );  
  end 
 
ALU_Controller ALU_Controller_SIMD(
    .rst                      (rst),
    .clk                      (clk),
    .command_buffer(command_pre),
    .parallel_get_max         (parallel_get_max),
    .sum_exp                  (sum_exp),
    .exp_div_sum_exp          (exp_div_sum_exp),
    .u_compute                (u_compute),
    .Sigma_compute            (Sigma_compute),
    .LAYER_Normal                (LAYER_Normal),
    .rms_compute              (rms_compute),
    .Rms_Normal               (Rms_Normal),
    .parallel_SILU            (parallel_SILU),
    .parallel_ADD             (parallel_ADD),
    .parallel_MUL             (parallel_MUL)
);
endmodule
