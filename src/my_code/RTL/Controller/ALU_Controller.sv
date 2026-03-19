`timescale 1ns/1ps
import Config_pkg::*;
module ALU_Controller(
input logic rst,
input logic clk,
(*MAX_FANOUT=20*) input logic parallel_get_max,
(*MAX_FANOUT=20*) input logic sum_exp,
(*MAX_FANOUT=20*) input logic exp_div_sum_exp,
(*MAX_FANOUT=20*) input logic u_compute,
(*MAX_FANOUT=20*) input logic Sigma_compute,
(*MAX_FANOUT=20*) input logic LAYER_Normal,
(*MAX_FANOUT=20*) input logic rms_compute,
(*MAX_FANOUT=20*) input logic Rms_Normal,
(*MAX_FANOUT=20*) input logic parallel_SILU,
(*MAX_FANOUT=20*) input logic parallel_ADD,
(*MAX_FANOUT=20*) input logic parallel_MUL,
(*MAX_FANOUT=15*) output logic [3:0] command_buffer//command                                                                                                    
    ); 
    (*MAX_FANOUT=10*) logic [3:0] cs,ns;
    localparam IDLE = 4'd0;
    localparam SOFT_MAX_1 = 4'd1;
    localparam SOFT_MAX_2 = 4'd2;
    localparam SOFT_MAX_3 = 4'd3;
    localparam LAYERNORM_1 = 4'd4;
    localparam LAYERNORM_2 = 4'd5;
    localparam LAYERNORM_3 = 4'd12;
    localparam RMSNPRM_1 = 4'd6;
    localparam RMSNPRM_2 = 4'd7;
    localparam SILU = 4'd8;
    localparam ADD = 4'd9;
    localparam MUL = 4'd10;
    localparam WAITING_FOR = 4'd11;
    logic [47:0] sum_16_PIPE;
    (*MAX_FANOUT=20*) logic sum_16;
    (*MAX_FANOUT=20*) logic bigest,bigest_buffer,bigest_buffer1,bigest_buffer2,bigest_buffer3;
    (*MAX_FANOUT=80*) logic [3:0] command;
    
    assign bigest = (command_buffer[1]);//==4'd2||);
    assign sum_16 = (command_buffer == 4'd9);
    always_ff@(posedge clk) begin
    /*if(rst) begin 
    bigest_buffer <= 0;
    sum_16_PIPE <= '0;
    end else*/ begin
    command_buffer <= command;
    bigest_buffer <= bigest;
    bigest_buffer1 <= bigest_buffer;
    bigest_buffer2 <= bigest_buffer1;
    bigest_buffer3 <= bigest_buffer2;
    sum_16_PIPE[0] <= sum_16;
    for(integer i=0;i<47;i++) begin
    sum_16_PIPE[i+1] <= sum_16_PIPE[i];
    end end
    end
integer i;
always_comb begin
 command = 4'd0;
 ns = IDLE;
 case(cs)   
 IDLE:
 if(parallel_get_max) begin
 command = 4'd1;
 ns = SOFT_MAX_1;
 end 
 else if(u_compute) begin
 command = 4'd6;
 ns = LAYERNORM_1;
 end 
 else if(rms_compute) begin
 command = 4'd11;
 ns = RMSNPRM_1;
 end 
 else if(parallel_SILU) begin
 command = 4'd13;
 ns = SILU;
 end  
 else if(parallel_MUL) begin
 command = 4'd15;                        
 ns = MUL;
 end 
 else if(parallel_ADD) begin
 command = 4'd14;
 ns = ADD;
 end    
  
        
 SOFT_MAX_1:if(parallel_get_max) begin
 command = 4'd1;
 ns = SOFT_MAX_1;
 end 
 else begin
 command = 4'd4;
 ns = SOFT_MAX_2;
 end
 
 SOFT_MAX_2:
 if(sum_exp) begin
 command = 4'd4;
 ns = SOFT_MAX_2;
 end 
 else begin
 command = 4'd4;
 ns = WAITING_FOR;
 end     
 
 WAITING_FOR:begin
 if(exp_div_sum_exp) begin
 command = 4'd5;                       
 ns = SOFT_MAX_3;
 end
 else begin
 command = 4'd4;
 ns = WAITING_FOR;
 end end
  
 SOFT_MAX_3:begin
 if(exp_div_sum_exp) begin
 command = 4'd5;                       
 ns = SOFT_MAX_3;
 end /*else begin
 ns = IDLE;
 end*/ end 
 
 
 
 LAYERNORM_1:if(u_compute) begin
 command = 4'd6;
 ns = LAYERNORM_1;
 end else if(Sigma_compute)begin
 command = 4'd8;
 ns = LAYERNORM_2;
 end
 else begin
 command = 4'd7;
 ns = LAYERNORM_1;
 end 
 
 
 LAYERNORM_2:if(Sigma_compute) begin
 command = 4'd8;
 ns = LAYERNORM_2;
 end else if(LAYER_Normal)begin
 command = 4'd11;     
 ns = LAYERNORM_3;
 end else begin
 command = 4'd7;     
 ns = LAYERNORM_2;  
 end
 
 LAYERNORM_3:begin
 if(LAYER_Normal) begin
 command = 4'd11;     
 ns = LAYERNORM_3; 
 end /*else begin
 //command = 4'd13;     
 ns = IDLE; 
 end*/
 end
 
 RMSNPRM_1:if(rms_compute) begin
 command = 4'd8;
 ns = RMSNPRM_1;        
 end else if(Rms_Normal)begin
 command = 4'd11;
 ns = RMSNPRM_2;
 end else begin
 command = 4'd7;
 ns = RMSNPRM_1;
 end 
          
 RMSNPRM_2:if(Rms_Normal) begin
 command = 4'd11;
 ns = RMSNPRM_2;
 end /*else begin
 ns = IDLE;     
 end    */ 
 
 SILU:if(parallel_SILU) begin
 command = 4'd13;              
 ns = SILU;
 end /*else begin
 ns = IDLE; 
 end   */
        
 ADD:if(parallel_ADD) begin
 command = 4'd14;           
 ns = ADD;
 end /*else begin
 ns = IDLE;
 end       */
 MUL:if(parallel_MUL) begin
 command = 4'd15;                        
 ns = MUL;
 end/* else begin
 ns = IDLE;
 end      */         
endcase
end    
always_ff@(posedge clk) begin
if(rst) cs <= IDLE;
else cs <= ns;
end
endmodule