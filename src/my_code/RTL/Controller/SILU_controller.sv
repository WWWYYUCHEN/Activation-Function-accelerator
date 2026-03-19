`timescale 1ns/1ps
import Config_pkg::*;
module SILU_controller#(
parameter bigest_parallel_cols = 2
)(
   input  logic        rst,                
    clk, 
    input logic [2:0]controller_ns,controller_cs,
    output logic END_COMPUTE,
    input logic [2:0]Activate_type,/// 001MUL   010ADD  011softmax  100LayerNorm  101RMSNorm  110SiLU  111GELU
    output logic rd_en_buffer,     
    output logic ALU_OUT_en_buffer,  
    output logic [1:0] cs,ns, // Next state and current state
    output logic [9:0] current_store_addr,
    output logic [10:0]current_addr,
    output logic [10:0] next_addr           
    );
    always_ff@(posedge clk or posedge rst) begin
    if(rst) 
    current_store_addr <= 0;
    else if(current_store_addr == 768) begin
    current_store_addr <= '0;
    end
    else if(ALU_OUT_en_buffer)
    current_store_addr <= current_store_addr + 1;
    end
    assign END_COMPUTE = (current_store_addr==768);
    
    localparam IDLE = 2'b00;
    localparam COMPUTE = 2'b01;
    localparam waitfor = 2'b11;
    localparam WAITING = 2'b10;   
    logic [35:0] ALU_OUT_en_P;
    logic rd_en,rd_en_buffer_middle,rd_en_buffer_middle1,rd_en_buffer_middle2,rd_en_buffer_middle3;   
    logic ALU_OUT_en,ALU_OUT_en_middle;
    always_comb begin
    rd_en = 0;
    ALU_OUT_en = 0;
    next_addr = '0;
    ns = IDLE;
    case (cs)
      IDLE: begin
      if (controller_cs==3'b011 && Activate_type==3'd6) begin
      rd_en = 1;
      ns = COMPUTE;
      end else begin
      ns = IDLE;
      end end
      
      COMPUTE:begin 
      if(current_addr==768-1)  begin
      next_addr = current_addr + 1;
      ALU_OUT_en = 1;
      ns = WAITING;
      end else begin
      rd_en = 1;
      ALU_OUT_en = 1;
      next_addr = current_addr + 1;
      ns = COMPUTE;  
      end end
      
      WAITING: begin
      if(END_COMPUTE) begin
      ns = waitfor;
      end else begin
      next_addr = current_addr + 1;
      ns = WAITING;  
      end end
      
      waitfor:begin
      ns = IDLE;  
      end
    endcase
  end
    
    always_ff @(posedge clk or posedge rst) begin
    if (rst) cs <= IDLE;  // Reset current state to IDLE
    else if(controller_cs==3'b011) cs <= ns;  // Transition to next state
    else cs <= IDLE;
    end 
       integer i;
    always_ff @(posedge clk or posedge rst) begin
    if (rst) begin 
    current_addr <= '0;  // Reset current state to IDLE
    ALU_OUT_en_middle <= 0;
    rd_en_buffer_middle <= 0;
    rd_en_buffer_middle1 <= 0;
    rd_en_buffer_middle2 <= 0;
    rd_en_buffer_middle3 <= 0;
    rd_en_buffer <= 0;
    ALU_OUT_en_buffer <= 0;
    ALU_OUT_en_P <= 0;
    end else begin
    current_addr <= next_addr;  // Transition to next state
    rd_en_buffer_middle <= rd_en;
    rd_en_buffer_middle1 <= rd_en_buffer_middle;
    rd_en_buffer_middle2 <= rd_en_buffer_middle1;
    rd_en_buffer_middle3 <= rd_en_buffer_middle2;
    rd_en_buffer <= rd_en_buffer_middle3;
    ALU_OUT_en_P[0] <= ALU_OUT_en; 
    for(i=0;i<35;i++) begin
    ALU_OUT_en_P[i+1] <= ALU_OUT_en_P[i];
    end
    ALU_OUT_en_buffer <= ALU_OUT_en_P[35]; 
    end end
    endmodule
