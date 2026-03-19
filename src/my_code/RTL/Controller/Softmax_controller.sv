`timescale 1ns/1ps
import Config_pkg::*;
module Softmax_controller#(
parameter bigest_parallel_cols = 2
)(
   input  logic        rst,                
    clk, 
    input logic [2:0]controller_ns,controller_cs,
    output logic END_COMPUTE,
    input logic [2:0]Activate_type,/// 001MUL   010ADD  011softmax  100LayerNorm  101RMSNorm  110SiLU  111GELU
    output logic rd_en_buffer,           
    output logic ALU_OUT_en_buffer,      
    output logic [2:0] cs,ns, // Next state and current state
    output logic [9:0] current_store_addr,
    output logic [10:0]current_addr,
    output logic [10:0] next_addr           
    );
    logic ALU_out_pre;
    logic count;
    always_ff@(posedge clk or posedge rst) begin
    if(rst) begin
        current_store_addr <= 0;
        count <= 0;
    end
    else if(ALU_OUT_en_buffer) begin
        current_store_addr <= current_store_addr + 1;
    end 
    else if(current_store_addr == 768 || END_COMPUTE) begin
        count <= ~count;
        current_store_addr <= '0;
    end
    end
    assign END_COMPUTE = (current_store_addr==384) && count;
    
    
    localparam IDLE = 3'b000;                  
    localparam MAX_COMPUTE = 3'b001;           
    localparam SUM_EXP = 3'b010;               
    localparam RESULT = 3'b011;                
    localparam WAITING = 3'b100;
    localparam WAITING_1 = 3'b101;       
    localparam WAITING_2 = 3'b110;     
        logic [5:0]WAITING_2_buffer;                          
        logic not_SUM_EXP[0:100];
        logic [28:0] ALU_OUT_p;
    logic rd_en,rd_en_buffer_middle,rd_en_buffer_middle1;
    logic ALU_OUT_en;
    always @(posedge clk or posedge rst) begin
    if (rst) begin
        for (int i = 0; i < 101; i++) begin
            not_SUM_EXP[i] <= 1'b0;
        end
        ALU_OUT_p <= '0;
        WAITING_2_buffer <= 0;
    end else begin
        ALU_OUT_p[0] <= ALU_OUT_en;
        not_SUM_EXP[0] <= (cs!=SUM_EXP);
        for (int i = 1; i < 101; i++) begin
            not_SUM_EXP[i] <= not_SUM_EXP[i-1];
        end
        for(int i = 0 ; i<28;i++) begin
        ALU_OUT_p[i+1] <= ALU_OUT_p[i];
        end
        WAITING_2_buffer[0] <= (cs==WAITING_2);
         for(int i = 0 ; i<5;i++) begin
        WAITING_2_buffer[i+1] <= WAITING_2_buffer[i];
        end
    end
end
    

    always_comb begin
    next_addr = '0;
    rd_en = 0;
    ALU_OUT_en = 0;
    ALU_out_pre = 0;
    ns = IDLE;
    case (cs)
      IDLE: begin
      if (controller_cs==3'b011 && Activate_type==3'd3) begin
      rd_en = 1;
      ns = MAX_COMPUTE;
      end else begin
      ns = IDLE;
      end end
     
      MAX_COMPUTE:begin 
      if(current_addr ==(385))  begin
      rd_en = 1;
      //next_addr = current_addr + 1;
      ns = SUM_EXP;
      end else begin
      rd_en = 1;
      next_addr = current_addr + 1;
      ns = MAX_COMPUTE;  
      end end
      
      SUM_EXP: begin
      if(current_addr==767)  begin
      ALU_out_pre = ALU_OUT_p[22];
      ALU_OUT_en = 1;
      rd_en = 1;
      ns = WAITING;
      end else begin
      ALU_out_pre = ALU_OUT_p[22];
      ALU_OUT_en = 1;
      rd_en = 1;
      next_addr = current_addr + 1;
      ns = SUM_EXP;  
      end end
      
      WAITING:
      if(not_SUM_EXP[68])
      begin
      ALU_out_pre = ALU_OUT_p[22];
      next_addr = current_addr + 1;
      rd_en = 1;
      ALU_OUT_en = 1;
      ns = RESULT;
      end
      else begin
      ALU_out_pre = ALU_OUT_p[22];
      next_addr = 1024;
      rd_en = 1;
      ns = WAITING;
      end
      
      RESULT: begin
      if(current_addr==1024 + 384-1)  begin
      ALU_out_pre = ALU_OUT_p[17];
      ALU_OUT_en = 1;
      rd_en = 1;
      ns = WAITING_1;
      end else begin
      ALU_out_pre = ALU_OUT_p[17];
      ALU_OUT_en = 1;
      rd_en = 1;
      next_addr = current_addr + 1;
      ns = RESULT;  
      end  end
      
      WAITING_1: begin
      if(END_COMPUTE) begin
      ns = IDLE;
      end else begin
      ALU_out_pre = ALU_OUT_p[17];
      ns = WAITING_1;
      end end
    endcase
  end
    
    always_ff @(posedge clk or posedge rst) begin
    if (rst) cs <= IDLE;  // Reset current state to IDLE
    else if(controller_cs==3'b011) cs <= ns;  // Transition to next state
    else cs <= IDLE;
    end 
    
always_ff @(posedge clk or posedge rst) begin
    if (rst) begin 
    current_addr <= '0;  // Reset current state to IDLE
    rd_en_buffer_middle <= 0;
    rd_en_buffer_middle1 <= 0;
    rd_en_buffer <= 0;
    ALU_OUT_en_buffer <= 0;//ALU_OUT_p[28];
    end else begin
    current_addr <= next_addr;  // Transition to next state
    rd_en_buffer_middle <= rd_en;
    rd_en_buffer_middle1 <= rd_en_buffer_middle;
    rd_en_buffer <= rd_en_buffer_middle1;
    ALU_OUT_en_buffer <= ALU_out_pre;//ALU_OUT_p[28];
    end end
    
    endmodule