`timescale 1ns/1ps
import Config_pkg::*;
module COMPUTE_controller
#(
parameter Compute_time = 64/pipe_line_num,
parameter bigest_parallel_cols = bigest_parallel_cols
)(
input logic rst,
input logic clk,
input logic [2:0] controller_ns,controller_cs,Activate_type,
output logic END_COMPUTE,
output logic parallel_get_max,
output logic sum_exp,
output logic exp_div_sum_exp,
output logic u_compute,
output logic Sigma_compute,
output logic LAYER_Normal,
output logic rms_compute,
output logic Rms_Normal,
output logic parallel_SILU,
output logic parallel_ADD,
output logic parallel_MUL,

output logic rd_en,
output logic ALU_out_en,

output logic [9:0] current_store_addr,
output logic [9+1:0] current_addr_Y,
output logic [9+1:0] current_addr_X
    );
 
logic [9:0] Dsize_buffer;    
logic MUL_rd_en,ADD_rd_en,Softmax_rd_en,SILU_rd_en,RMS_rd_en,Layer_rd_en,GELU_rd_en;               
logic MUL_ALU_OUT_en,ADD_ALU_OUT_en,Softmax_ALU_OUT_en,SILU_ALU_OUT_en,RMS_ALU_OUT_en,Layer_ALU_OUT_en,GELU_ALU_OUT_en; 
logic [2:0] 
cs_Softmax,ns_Softmax,cs_RMSNorm,ns_RMSNorm;
logic [3:0] cs_LayerNorm,ns_LayerNorm;
logic [1:0] 
cs_GELU,ns_GELU,
cs_SILU,ns_SILU,
cs_ADD,ns_ADD,
cs_MUL,ns_MUL;
logic [9:0] 
current_store_addr_Softmax,
current_store_addr_LayerNorm,
current_store_addr_RMSNorm,
current_store_addr_SILU,
current_store_addr_GELU,
current_store_addr_ADD,
current_store_addr_MUL;
logic [10:0] 
current_addr_Softmax,
current_addr_LayerNorm,
current_addr_RMSNorm,
current_addr_SILU,
current_addr_GELU,
current_addr_ADD,
current_addr_MUL;
logic [10:0] 
next_addr_Softmax,         
next_addr_LayerNorm,       
next_addr_RMSNorm,         
next_addr_SILU,    
next_addr_GELU,
next_addr_ADD,             
next_addr_MUL;        
logic [6:0]END_COMPUTE_pre;
always_comb begin
case(Activate_type) 
3'd1: begin
current_store_addr = current_store_addr_MUL;
current_addr_Y = current_addr_MUL;
current_addr_X = current_addr_MUL;
end
3'd2: begin
current_store_addr = current_store_addr_ADD;
current_addr_Y = current_addr_ADD;
current_addr_X = current_addr_ADD;
end 
3'd3: begin
current_store_addr = current_store_addr_Softmax;
current_addr_Y = current_addr_Softmax + 384;
current_addr_X = current_addr_Softmax;
end 
3'd4: begin
current_store_addr = current_store_addr_LayerNorm;
current_addr_Y = current_addr_LayerNorm + 384;
current_addr_X = current_addr_LayerNorm;
end 
3'd5: begin
current_store_addr = current_store_addr_RMSNorm;
current_addr_Y = current_addr_RMSNorm + 384;
current_addr_X = current_addr_RMSNorm;
end 
3'd6: begin
current_store_addr = current_store_addr_SILU;
current_addr_Y = current_addr_SILU - 18;
current_addr_X = current_addr_SILU;
end 
3'd7: begin
current_store_addr = current_store_addr_GELU;
current_addr_Y = current_addr_GELU - 21;
current_addr_X = current_addr_GELU;
end
default: begin
current_store_addr = 0;
current_addr_Y = 0;
current_addr_X = '0;
end
endcase
end     
always_ff@(posedge clk) begin
 END_COMPUTE  <= |(END_COMPUTE_pre);
 end
//assign END_COMPUTE = ALU_out_en;

assign rd_en = MUL_rd_en||ADD_rd_en||Softmax_rd_en||SILU_rd_en||RMS_rd_en||Layer_rd_en||GELU_rd_en;
assign ALU_out_en = MUL_ALU_OUT_en||ADD_ALU_OUT_en||Softmax_ALU_OUT_en||
SILU_ALU_OUT_en||RMS_ALU_OUT_en||Layer_ALU_OUT_en||GELU_ALU_OUT_en;
reg parallel_get_max_pipe [0:3];
reg sum_exp_pipe [0:2];
reg exp_div_sum_exp_pipe [0:2];

// ��ˮ���߼�
always @(posedge clk or posedge rst) begin
    if (rst) begin
        parallel_get_max_pipe[0] <= 1'b0;
        parallel_get_max_pipe[1] <= 1'b0;
        parallel_get_max_pipe[2] <= 1'b0; 
        parallel_get_max_pipe[3] <= 1'b0;    
        sum_exp_pipe[0] <= 1'b0;
        sum_exp_pipe[1] <= 1'b0;
        sum_exp_pipe[2] <= 1'b0;  
        exp_div_sum_exp_pipe[0] <= 1'b0;
        exp_div_sum_exp_pipe[1] <= 1'b0;
        exp_div_sum_exp_pipe[2] <= 1'b0;
    end else begin
        parallel_get_max_pipe[0] <= (cs_Softmax == 3'b001);
        sum_exp_pipe[0] <= (cs_Softmax == 3'b010);
        exp_div_sum_exp_pipe[0] <= (cs_Softmax == 3'b011||cs_Softmax == 3'b101);
        parallel_get_max_pipe[1] <= parallel_get_max_pipe[0];
        sum_exp_pipe[1] <= sum_exp_pipe[0];
        exp_div_sum_exp_pipe[1] <= exp_div_sum_exp_pipe[0];
        parallel_get_max_pipe[2] <= parallel_get_max_pipe[1];
        sum_exp_pipe[2] <= sum_exp_pipe[1];
        exp_div_sum_exp_pipe[2] <= exp_div_sum_exp_pipe[1];
        parallel_get_max_pipe[3] <= parallel_get_max_pipe[2];
        
    end
end
always_ff@(posedge clk) begin
parallel_get_max <= parallel_get_max_pipe[2];
sum_exp <= sum_exp_pipe[1];
exp_div_sum_exp <= exp_div_sum_exp_pipe[1];

u_compute <= (cs_LayerNorm==4'b0001||cs_LayerNorm==4'b0011);
Sigma_compute <= (cs_LayerNorm==4'b0010 || cs_LayerNorm==4'b1000);///LayerNorm
LAYER_Normal <= (cs_LayerNorm==4'b0110||cs_LayerNorm==4'b0111);
rms_compute <= (cs_RMSNorm==3'b001||cs_RMSNorm==3'b100);
Rms_Normal <= (cs_RMSNorm==3'b010||cs_RMSNorm == 3'b011);
parallel_SILU <= (cs_SILU != 2'b00 || cs_GELU != 2'b00);
parallel_ADD <= (cs_ADD!=2'b00);
parallel_MUL <= (cs_MUL!=2'b00);
end

/// 001MUL   010ADD  011softmax  100LayerNorm  101RMSNorm  110SiLU  111GELU
Softmax_controller #(
.bigest_parallel_cols(bigest_parallel_cols)
)Softmax_controller (
    .rst                (rst),
    .clk                (clk),
    .controller_ns      (controller_ns),  
    .controller_cs      (controller_cs), 
    .Activate_type      (Activate_type), 
    .END_COMPUTE   (END_COMPUTE_pre[0]),
    .cs                 (cs_Softmax), 
    .ns                 (ns_Softmax), 
    .rd_en_buffer(Softmax_rd_en),          
    .ALU_OUT_en_buffer(Softmax_ALU_OUT_en),
    .current_store_addr(current_store_addr_Softmax),
    .current_addr       (current_addr_Softmax), 
    .next_addr          (next_addr_Softmax) 
);

LayerNorm_controller #(
.bigest_parallel_cols(bigest_parallel_cols)
)
LayerNorm_controller(
    .rst                (rst),
    .clk                (clk),
    .controller_ns      (controller_ns),  // 3-bit
    .controller_cs      (controller_cs),  // 3-bit
    .Activate_type      (Activate_type),  // 3-bit
    .END_COMPUTE   (END_COMPUTE_pre[1]),
    .cs                 (cs_LayerNorm),  // 2-bit
    .ns                 (ns_LayerNorm),  // 2-bit
    .rd_en_buffer(Layer_rd_en),
    .ALU_OUT_en_buffer(Layer_ALU_OUT_en),
    .current_store_addr(current_store_addr_LayerNorm),
    .current_addr       (current_addr_LayerNorm),  // 10-bit
    .next_addr          (next_addr_LayerNorm)   // 10-bit
);


RMSNorm_controller#(
.bigest_parallel_cols(bigest_parallel_cols)
) RMSNorm_controller
(
    .rst                (rst),
    .clk                (clk),
    .controller_ns      (controller_ns),  // 3-bit
    .controller_cs      (controller_cs),  // 3-bit
    .Activate_type      (Activate_type),  // 3-bit
    .END_COMPUTE   (END_COMPUTE_pre[2]),
    .cs                 (cs_RMSNorm),  // 2-bit
    .ns                 (ns_RMSNorm),  // 2-bit
    .rd_en_buffer(RMS_rd_en),
    .ALU_OUT_en_buffer(RMS_ALU_OUT_en),
    .current_store_addr(current_store_addr_RMSNorm),
    .current_addr       (current_addr_RMSNorm),  // 10-bit
    .next_addr          (next_addr_RMSNorm)   // 10-bit
);
   

SILU_controller#(
.bigest_parallel_cols(bigest_parallel_cols)
) SILU_controller
(
    .rst                (rst),
    .clk                (clk),
    .END_COMPUTE   (END_COMPUTE_pre[3]),
    .controller_ns      (controller_ns),  // 3-bit
    .controller_cs      (controller_cs),  // 3-bit
    .Activate_type      (Activate_type),  // 3-bit
    .rd_en_buffer(SILU_rd_en),
    .ALU_OUT_en_buffer(SILU_ALU_OUT_en),
    .cs                 (cs_SILU),  // 2-bit
    .ns                 (ns_SILU),  // 2-bit
    .current_store_addr(current_store_addr_SILU),
    .current_addr       (current_addr_SILU),  // 10-bit
    .next_addr          (next_addr_SILU)   // 10-bit
);


ADD_controller#(
.bigest_parallel_cols(bigest_parallel_cols)
) ADD_controller
(
    .rst                (rst),
    .clk                (clk),
    .controller_ns      (controller_ns),  // 3-bit
    .controller_cs      (controller_cs),  // 3-bit
    .END_COMPUTE   (END_COMPUTE_pre[4]),
    .Activate_type      (Activate_type),  // 3-bit
    .cs                 (cs_ADD),  // 2-bit
    .ns                 (ns_ADD),  // 2-bit
    .rd_en_buffer(ADD_rd_en),             
    .ALU_OUT_en_buffer(ADD_ALU_OUT_en),   
    .current_store_addr(current_store_addr_ADD),
    .current_addr       (current_addr_ADD),  // 10-bit
    .next_addr          (next_addr_ADD)   // 10-bit
);


MUL_controller#(
.bigest_parallel_cols(bigest_parallel_cols)
) MUL_controller
(
    .rst                (rst),
    .clk                (clk),
    .controller_ns      (controller_ns),  // 3-bit
    .controller_cs      (controller_cs),  // 3-bit
    .END_COMPUTE   (END_COMPUTE_pre[5]),
    .Activate_type      (Activate_type),  // 3-bit
    .cs                 (cs_MUL),  // 2-bit
    .ns                 (ns_MUL),  // 2-bit
    .rd_en_buffer(MUL_rd_en),
    .ALU_OUT_en_buffer(MUL_ALU_OUT_en),
    .current_store_addr(current_store_addr_MUL),
    .current_addr       (current_addr_MUL),  // 10-bit
    .next_addr          (next_addr_MUL)   // 10-bit
);
  
  GELU_Controller GELU_Controller(
    .rst                (rst),
    .clk                (clk),
    .controller_ns      (controller_ns),  // 3-bit
    .controller_cs      (controller_cs),  // 3-bit
    .END_COMPUTE   (END_COMPUTE_pre[6]),
    .Activate_type      (Activate_type),  // 3-bit
    .cs                 (cs_GELU),  // 2-bit
    .ns                 (ns_GELU),  // 2-bit
    .rd_en_buffer(GELU_rd_en),
    .ALU_OUT_en_buffer(GELU_ALU_OUT_en),
    .current_store_addr(current_store_addr_GELU),
    .current_addr       (current_addr_GELU),  // 10-bit
    .next_addr          (next_addr_GELU)   // 10-bit
  );


endmodule