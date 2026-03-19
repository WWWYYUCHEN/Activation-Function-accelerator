`timescale 1ns/1ps
import Config_pkg::*;
module LayerNorm_controller#(
parameter bigest_parallel_cols = 1
)(
   input  logic        rst,                
    clk, 
    input logic [2:0]controller_ns,controller_cs,
    output logic END_COMPUTE,
    input logic [2:0]Activate_type,/// 001MUL   010ADD  011softmax  100LayerNorm  101RMSNorm  110SiLU  111GELU
    output logic rd_en_buffer,           
    output logic ALU_OUT_en_buffer,  
    output logic [3:0] cs,ns, // Next state and current state
    output logic [9:0] current_store_addr,    
    output logic [10:0]current_addr,
    output logic [10:0] next_addr           
    );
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
    
    localparam IDLE = 4'b000;
    localparam Mu_COMPUTE = 4'b0001;
    localparam Sigma_COMPUTE = 4'b0010;   
    localparam WAITING_1 = 4'b0011;
    localparam WAITING_2 = 4'b0100;
    localparam WAITING_3 = 4'b0101;
    localparam WAITING_4 = 4'b0111;
    localparam LAYERNORM_COMPUTE = 4'b0110;
    localparam WAITING_5 = 4'b1000;
    logic [18:0] ALU_OUT_BUFFER;
   logic rd_en,rd_en_buffer_middle,rd_en_buffer_middle1,rd_en_buffer_middle2,rd_en_buffer_middle3;
   logic ALU_OUT_en;
   logic ALU_OUT_pre;
   logic not_SUM_EXP[0:80];
    always @(posedge clk or posedge rst) begin
    if (rst) begin
        for (int i = 0; i < 81; i++) begin
            not_SUM_EXP[i] <= 1'b0;
        end
    end else begin
        not_SUM_EXP[0] <= (cs!=Mu_COMPUTE && cs!=Sigma_COMPUTE && cs!=LAYERNORM_COMPUTE);
        for (int i = 1; i < 81; i++) begin
            not_SUM_EXP[i] <= not_SUM_EXP[i-1];
        end
    end
end


    always_comb begin
    next_addr = '0;
    ns = IDLE;  
    rd_en = 0;
    ALU_OUT_en = 0;
    ALU_OUT_pre = 0;
    case (cs)
      IDLE: begin
      if (controller_cs==3'b011 && Activate_type==3'd4) begin
      rd_en = 1;
      ns = Mu_COMPUTE;
      end else begin
      ns = IDLE;
      end end
     
      Mu_COMPUTE:begin 
      if(current_addr==383)  begin
      rd_en = 1;
      ns = WAITING_1;
      end else begin
      rd_en = 1;
      next_addr = current_addr + 1;
      ns = Mu_COMPUTE;  
      end end
      
      WAITING_1:begin
      if(not_SUM_EXP[20]) begin
      rd_en = 1;
      ns = WAITING_2;
      end
      else begin
      rd_en = 1;
      ns = WAITING_1;
      end end
      
      WAITING_2:begin
      if(not_SUM_EXP[67]) begin
      ALU_OUT_en = 1;
      rd_en = 1;
      next_addr = current_addr + 1;
      ns = Sigma_COMPUTE;
      end
      else if(not_SUM_EXP[66]) begin
      ALU_OUT_en = 1;
      rd_en = 1;
      next_addr = current_addr + 1;
      ns = WAITING_2;
      end else begin
      rd_en = 1;
      ns = WAITING_2;
      end end
      
      
      
      Sigma_COMPUTE: begin
      if(current_addr==767)  begin
      ALU_OUT_pre = ALU_OUT_BUFFER[12];
      ALU_OUT_en = 1;
      rd_en = 1;
      ns = WAITING_5;
      end else begin
      ALU_OUT_pre = ALU_OUT_BUFFER[12];
      ALU_OUT_en = 1;
      rd_en = 1;
      next_addr = current_addr + 1;
      ns = Sigma_COMPUTE;  
      end end
      
      WAITING_5:begin
      if(not_SUM_EXP[20]) begin
      rd_en = 1;
      ALU_OUT_pre = ALU_OUT_BUFFER[12];
      ns = WAITING_3;
      end
      else begin
      rd_en = 1;
      ALU_OUT_pre = ALU_OUT_BUFFER[12];
      ns = WAITING_5;
      end end
      
      
      
      WAITING_3:begin
      if(not_SUM_EXP[80]) begin
      rd_en = 1;
      ALU_OUT_en = 1;
      next_addr = current_addr + 1;
      ns = LAYERNORM_COMPUTE;
      end
      else if(not_SUM_EXP[79]) begin
      rd_en = 1;
      ALU_OUT_en = 1;
      next_addr = 1024;
      ns = WAITING_3;
      end else begin
      ALU_OUT_pre = ALU_OUT_BUFFER[12];
      rd_en = 1;    
      ns = WAITING_3;            
      end end
      
      LAYERNORM_COMPUTE:begin
      if(current_addr==1024 + 383)  begin
      ALU_OUT_pre = ALU_OUT_BUFFER[18];
      //ALU_OUT_en = 1;
      rd_en = 1;
      ns = WAITING_4;
      end else begin
      ALU_OUT_pre = ALU_OUT_BUFFER[18];
      rd_en = 1;
      ALU_OUT_en = 1;
      next_addr = current_addr + 1;
      ns = LAYERNORM_COMPUTE;  
      end end
      
      WAITING_4:begin
      if(END_COMPUTE) begin
      ns = IDLE;
      end
      else begin
      ALU_OUT_pre = ALU_OUT_BUFFER[18];
      ns = WAITING_4;            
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
    rd_en_buffer_middle2 <= 0;
    rd_en_buffer_middle3 <= 0;
    rd_en_buffer <= 0;
    ALU_OUT_en_buffer <= 0;    
    ALU_OUT_BUFFER <= '0;
    //ALU_OUT_pre <= '0;
    end else begin
    current_addr <= next_addr;  
    rd_en_buffer_middle <= rd_en;
    rd_en_buffer_middle1 <= rd_en_buffer_middle;
    rd_en_buffer_middle2 <= rd_en_buffer_middle1;
    rd_en_buffer_middle3 <= rd_en_buffer_middle2;
    rd_en_buffer <= rd_en_buffer_middle3;
    ALU_OUT_BUFFER[0] <= ALU_OUT_en;
    for(int i=0;i<18;i++) begin
    ALU_OUT_BUFFER[i+1] <= ALU_OUT_BUFFER[i];
    end
    ALU_OUT_en_buffer <= ALU_OUT_pre;
    end end
    
    endmodule
    /*import Config_pkg::*;
module LayerNorm_controller#(
parameter bigest_parallel_cols = 2
)(
   input  logic        rst,                
    clk, 
    input logic [9:0]Dsize,
    input logic [2:0]controller_ns,controller_cs,
    input logic END_COMPUTE,
    input logic over_Compute,
    input logic [2:0]Activate_type,/// 001MUL   010ADD  011softmax  100LayerNorm  101RMSNorm  110SiLU  111GELU
    output logic rd_en_buffer,           
    output logic ALU_OUT_en_buffer,  
    output logic [$clog2(bigest_parallel_cols):0] addr_stride_buffer,
    output logic [2:0] cs,ns, // Next state and current state
    output logic [9:0]current_addr,
    output logic [9:0] next_addr           
    );
    localparam IDLE = 3'b000;
    localparam Mu_COMPUTE = 3'b001;
    localparam Sigma_COMPUTE = 3'b010;   
    localparam WAITING_1 = 3'b011;
    localparam WAITING_2 = 3'b100;
    localparam WAITING_3 = 3'b101;
    localparam LAYERNORM_COMPUTE = 3'b110;
    logic
    ALU_OUT_en_delay1,
    ALU_OUT_en_delay2,
    ALU_OUT_en_delay3,
    ALU_OUT_en_delay4,
    ALU_OUT_en_delay5,
    ALU_OUT_en_delay6,
    ALU_OUT_en_delay7;
   logic rd_en,rd_en_buffer_middle,rd_en_buffer_middle1;
   logic ALU_OUT_en,ALU_OUT_en_middle;
   logic [$clog2(bigest_parallel_cols):0] addr_stride;
   logic not_SUM_EXP[0:63];
   logic result_get[0:9];
    always @(posedge clk or posedge rst) begin
    if (rst) begin
        for (int i = 0; i < 64; i++) begin
            not_SUM_EXP[i] <= 1'b0;
        end
    end else begin
        not_SUM_EXP[0] <= (ns!=Mu_COMPUTE && ns!=Sigma_COMPUTE);
        for (int i = 1; i < 64; i++) begin
            not_SUM_EXP[i] <= not_SUM_EXP[i-1];
        end
    end
end


    always_comb begin
    addr_stride = '0;
    next_addr = '0;
    ns = IDLE;  
    rd_en = 0;
    ALU_OUT_en = 0;
    case (cs)
      IDLE: begin
      if (controller_ns==3'b011 && Activate_type==3'd4) begin
      rd_en = 1;
      addr_stride = bigest_parallel_cols;
      next_addr = 10'd0;
      ns = Mu_COMPUTE;
      end else begin
      ns = IDLE;
      end end
     
      Mu_COMPUTE:begin 
      if(current_addr==Dsize)  begin
      rd_en = 1;
      addr_stride = bigest_parallel_cols;
      next_addr = '0;
      ns = WAITING_1;
      end else begin
      rd_en = 1;
      addr_stride = bigest_parallel_cols;
      next_addr = current_addr + bigest_parallel_cols;
      ns = Mu_COMPUTE;  
      end end
      
      WAITING_1:begin
      if(not_SUM_EXP[8]) begin
      rd_en = 1;
      ns = WAITING_2;
      end
      else begin
      rd_en = 1;
      ns = WAITING_1;
      end end
      
      WAITING_2:begin
      if(not_SUM_EXP[52]) begin
      rd_en = 1;
      next_addr = current_addr + 1;
      ns = Sigma_COMPUTE;
      end
      else if(not_SUM_EXP[50]) begin
      rd_en = 1;
      next_addr = current_addr + 1;
      ns = WAITING_2;
      end else begin
      rd_en = 1;
      next_addr = 0;
      ns = WAITING_2;
      end end
      
      
      
      Sigma_COMPUTE: begin
      if(current_addr==Dsize + 26)  begin
     // ALU_OUT_en = 1;
      rd_en = 1;
      addr_stride = 'd1;
      next_addr = '0;
      ns = WAITING_3;
      end else begin
      rd_en = 1;
      addr_stride = 'd1;
      next_addr = current_addr + 1;
      ns = Sigma_COMPUTE;  
      end end
      
      WAITING_3:begin
      addr_stride = 'd1;
      if(END_COMPUTE&&over_Compute) begin
      ns = IDLE;
      end else if(END_COMPUTE&&~over_Compute) begin
      rd_en = 1;
      addr_stride = bigest_parallel_cols;
      next_addr = 10'd0;
      ns = Mu_COMPUTE;
      end 
      else if(not_SUM_EXP[36]&&not_SUM_EXP[37]) begin
      ns = WAITING_3;
      end
      else if(not_SUM_EXP[36]&&~not_SUM_EXP[37])begin
      ALU_OUT_en = 1;
      //rd_en = 1;
      ns = WAITING_3;
      end else begin
      rd_en = 1;                
      ns = WAITING_3;            
      end end
      
      LAYERNORM_COMPUTE:begin
      
      
      
      
      
      end
      
      
      
    endcase
  end
  
  
    
    always_ff @(posedge clk or posedge rst) begin
    if (rst) cs <= IDLE;  // Reset current state to IDLE
    else if(controller_ns==3'b011) cs <= ns;  // Transition to next state
    else cs <= IDLE;
    end 
    

    
    always_ff @(posedge clk or posedge rst) begin
    if (rst) begin 
    current_addr <= '0;  // Reset current state to IDLE
    addr_stride_buffer <= '0;
    ALU_OUT_en_middle <= 0;
    rd_en_buffer_middle <= 0;
    rd_en_buffer_middle1 <= 0;
    rd_en_buffer <= 0;
    ALU_OUT_en_buffer <= 0;    
    ALU_OUT_en_delay1 <= 0;
    ALU_OUT_en_delay2 <= 0;
    ALU_OUT_en_delay3 <= 0;
    ALU_OUT_en_delay4 <= 0;
    ALU_OUT_en_delay5 <= 0;
    ALU_OUT_en_delay6 <= 0;
    ALU_OUT_en_delay7 <= 0;
    end else begin
    addr_stride_buffer <= addr_stride;
    current_addr <= next_addr;  
    ALU_OUT_en_middle <= ALU_OUT_en;  
    rd_en_buffer_middle <= rd_en;
    rd_en_buffer_middle1 <= rd_en_buffer_middle;
    rd_en_buffer <= rd_en_buffer_middle1;
    ALU_OUT_en_delay1 <= ALU_OUT_en_middle;      // ��1���ӳ�
    ALU_OUT_en_delay2 <= ALU_OUT_en_delay1;      // ��2���ӳ�
    ALU_OUT_en_delay3 <= ALU_OUT_en_delay2;      // ��3���ӳ�
    ALU_OUT_en_delay4 <= ALU_OUT_en_delay3;      // ��4���ӳ�
    ALU_OUT_en_delay5 <= ALU_OUT_en_delay4;      // ��5���ӳ�
    ALU_OUT_en_delay6 <= ALU_OUT_en_delay5;
    ALU_OUT_en_delay7 <= ALU_OUT_en_delay6;
    ALU_OUT_en_buffer <= ALU_OUT_en_delay6;
    end end
    
    endmodule*/