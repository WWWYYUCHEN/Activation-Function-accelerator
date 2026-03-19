`timescale 1ns/1ps
import Config_pkg::*;
module RMSNorm_controller#(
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
    always_ff@(posedge clk or posedge rst) begin
    if(rst) begin
        current_store_addr <= 0;
    end
    else if(ALU_OUT_en_buffer) begin
        current_store_addr <= current_store_addr + 1;
    end 
    else if(current_store_addr == 384) begin
        current_store_addr <= '0;
    end
    end
    assign END_COMPUTE = (current_store_addr==384);
    
    localparam IDLE = 3'b000;
    localparam rms_COMPUTE = 3'b001;
    localparam RMSNorm_COMPUTE = 3'b010; 
    localparam WAITING =3'b011; 
    localparam WATIING_1 = 3'b100; 
    localparam WATIING_2 = 3'b101; 
    localparam WATIING_3 = 3'b110; 
    localparam WATIING_4 = 3'b111; 
    logic [23:0]ALU_OUT_P;
   logic rd_en,rd_en_buffer_middle,rd_en_buffer_middle1,rd_en_buffer_middle2,rd_en_buffer_middle3;
   logic ALU_OUT_en;
   logic not_SUM_EXP[0:69];
    always @(posedge clk or posedge rst) begin
    if (rst) begin
        ALU_OUT_P <= '0;
        for (int i = 0; i < 70; i++) begin
            not_SUM_EXP[i] <= 1'b0;
        end
    end else begin
        not_SUM_EXP[0] <= (cs!=rms_COMPUTE);
        for (int i = 1; i < 70; i++) begin
            not_SUM_EXP[i] <= not_SUM_EXP[i-1];
        end
        ALU_OUT_P[0] <= ALU_OUT_en;
       for(int i=0;i<23;i++) begin
       ALU_OUT_P[i+1] <= ALU_OUT_P[i];
    end
    end
end
   
   
    always_comb begin
    next_addr = '0;
    ns = IDLE;
    rd_en = 0;
    ALU_OUT_en = 0;
    case (cs)
      IDLE: begin
      if (controller_cs==3'b011 && Activate_type==3'd5) begin
      rd_en = 1;
      ns = rms_COMPUTE;
      end else begin
      ns = IDLE;
      end end
     
      rms_COMPUTE:begin 
      if((current_addr)==768+12)  begin
      rd_en = 1;
      ns = WATIING_1;
      end else begin
      rd_en = 1;
      next_addr = current_addr + 1;
      ns = rms_COMPUTE;  
      end end
      
      WATIING_1:begin
       if(not_SUM_EXP[15])
      begin
      rd_en = 1;
      ns = WATIING_2;
      end
      else begin
      rd_en = 1;
      ns = WATIING_1;
      end end
      
      WATIING_2:begin
      if(not_SUM_EXP[68])
      begin
      next_addr = current_addr + 1;
      rd_en = 1;
      ns = RMSNorm_COMPUTE;
      end
      else begin
      rd_en = 1;
      ns = WATIING_2;
      end end

      RMSNorm_COMPUTE: begin
      if(current_addr==384)  begin
      ALU_OUT_en = 1;
      rd_en = 1;
      ns = WAITING;
      end else begin
      ALU_OUT_en = 1;
      rd_en = 1;
      next_addr = current_addr + 1;
      ns = RMSNorm_COMPUTE;  
      end end
      
       WAITING: begin
      if(END_COMPUTE) begin
      ns = IDLE;
      end
      else begin
      ns = WAITING;
      end end
//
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
    rd_en_buffer_middle2 <= 0;
    rd_en_buffer_middle3 <= 0;
    rd_en_buffer <= 0;
    end else begin
    current_addr <= next_addr;  
    rd_en_buffer_middle <= rd_en;
    rd_en_buffer_middle1 <= rd_en_buffer_middle;
    rd_en_buffer_middle2 <= rd_en_buffer_middle1;
    rd_en_buffer_middle3 <= rd_en_buffer_middle2;
    rd_en_buffer <= rd_en_buffer_middle2;
    ALU_OUT_en_buffer <= ALU_OUT_P[16];
    end end
    
    endmodule