`timescale 1ns/1ps
module fp32_accumulator_768 (
    input  wire         clk,                // 系统时钟
    input  wire         rst,              // 低电平复位
    input  wire         start,              // 累加启动信号（高电平有效）
    input logic small_acc,
    input logic [31:0]  eps,
    input  wire [31:0]  data_in,            // 待累加的FP32数据输入
    input  wire         data_valid,         // 输入数据有效信号
    output reg  [31:0]  accum_result,       // 最终累加结果
    output reg          result_valid       // 结果有效信号
);
localparam ADDER_LATENCY = 8;          
localparam DATA_COUNT    = 768;         
localparam CNT_WIDTH     = 11;           
reg busy_stage1,busy_stage2;
logic [31:0] data_in_buffer;
reg [31:0] adder_a;                    
reg [31:0] adder_b;                  
logic [31:0] adder_out;              
logic valid_out,data_valid_buffer,data_valid_buffer1,valid_ACC;
reg [CNT_WIDTH-1:0] data_counter;      
logic [CNT_WIDTH-1:0] ACC_counter; 
reg [3:0] latency_cnt;        
reg input_done;                 
reg [31:0] adder_out_pipeline [0:ADDER_LATENCY-1];
always_ff@(posedge clk) begin
    data_in_buffer <= data_in;
    data_valid_buffer <= data_valid;
    data_valid_buffer1 <= data_valid_buffer;
end

assign ACC_counter = (small_acc?(DATA_COUNT/2):(DATA_COUNT)) - 2;

 floating_point_1 fp32_adder(
   .aclk(clk),
   .s_axis_a_tdata(adder_a),
   .s_axis_a_tvalid         (data_valid_buffer1||valid_ACC),
   .s_axis_b_tdata(adder_b),
   .s_axis_b_tvalid         (data_valid_buffer1||valid_ACC),
   .m_axis_result_tvalid   (valid_out),
   .m_axis_result_tdata    (adder_out)
  );  

integer i;
always @(posedge clk or posedge rst) begin
    if (rst) begin
        for (i = 1; i < ADDER_LATENCY; i = i + 1) begin
            adder_out_pipeline[i] <= 32'd0;
        end
    end else begin
        for (i = 1; i < ADDER_LATENCY; i = i + 1) begin
            adder_out_pipeline[i] <= adder_out_pipeline[i-1];
        end
    end
end
assign  adder_out_pipeline[0] = adder_out;


always @(posedge clk or posedge rst) begin
    if (rst) begin
        data_counter <= {CNT_WIDTH{1'b0}};
        busy_stage1 <= 1'b0;
        busy_stage2 <= 1'b0;
        input_done <= 1'b0;
        result_valid <= 1'b0;
    end else begin
        if (start && !busy_stage1 && !busy_stage2) begin
            busy_stage1 <= 1'b1;
            data_counter <= {CNT_WIDTH{1'b0}};
            input_done <= 1'b0;
            result_valid <= 1'b0;
        end else if (busy_stage1 && valid_out && !input_done) begin
            if (data_counter < ACC_counter) begin
                data_counter <= data_counter + 1'b1;
            end else begin
                data_counter <= {CNT_WIDTH{1'b0}};
                busy_stage1 <= 1'b0;
                busy_stage2 <= 1'b1;
                input_done <= 1'b1;
            end
            end else if(busy_stage2) begin
             if (data_counter < 36) begin
                data_counter <= data_counter + 1'b1;
                end else begin
                data_counter <= {CNT_WIDTH{1'b0}};
                result_valid <= 1;
                busy_stage2 <= 0;
                end 
            end
            else begin
                result_valid <= 0;
            end
        end
    end

always @(posedge clk or posedge rst) begin
    if (rst) begin
        adder_a <= 32'd0;  // 初始累加值为0
        adder_b <= 32'd0;
        valid_ACC <= 0;
    end else if (busy_stage1) begin
        adder_b <= data_in_buffer; 
        adder_a <= (valid_out) ? adder_out_pipeline[0]:eps;
        valid_ACC <= 0;
        end else if(busy_stage2) begin
        if(data_counter < 15) begin
        adder_b <= adder_out_pipeline[ADDER_LATENCY-2]; 
        adder_a <= adder_out_pipeline[ADDER_LATENCY-1];
        end 
        else if(data_counter < 28) begin
        adder_b <= adder_out_pipeline[ADDER_LATENCY-3]; 
        adder_a <= adder_out_pipeline[ADDER_LATENCY-1];
        end 
        else begin
        adder_b <= adder_out_pipeline[5]; 
        adder_a <= adder_out_pipeline[1];
        end
        valid_ACC <= 1;
        end else begin
        adder_b <= 0;
        adder_a <= 0;
        valid_ACC <= 0;
        end
    end 
assign accum_result =/* result_valid ? */adder_out_pipeline[1];
endmodule
