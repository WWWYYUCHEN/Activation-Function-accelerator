`timescale 1ns/1ps
import Config_pkg::*;
module ALU#(
parameter C_sign = 1,
parameter C_EXP_ADD = 8,
parameter C_FRAC_ADD = 10,
parameter C_FRAC_ADD_sum = 23,
parameter C_EXP_EXP_in = 8,
parameter C_FRAC_EXP_in = 7,
parameter C_FRAC_EXP_out = 9,//11
parameter C_EXP_SQRT = 8,
parameter C_FRAC_SQRT_in = 9,///10
parameter C_FRAC_SQRT_out = 9,///9
parameter C_EXP_DIV_in = 8,
parameter C_FRAC_DIV_in = 10,//11
parameter C_EXP_DIV_out = 8,
parameter C_FRAC_DIV_out = 7,
parameter C_FRAC_MUL = 16
)(
input logic clk,
input logic rst,
input logic latch,
input logic gelu_sign,
input logic [31:0] eps,
input logic [20:0] command_4,            
input logic [26:0] sum_command_buffer, 
(*MAX_FANOUT=20*) input logic [3:0]command,                                                                                                          
input logic [BITWIDTH-1:0]DATA_X,
input logic [BITWIDTH-1:0]DATA_Y,
//output logic
output logic [BITWIDTH-1:0]data_out1,
output logic [BITWIDTH-1:0]data_out
  );
  genvar i;
logic [C_sign+C_EXP_ADD+C_FRAC_ADD-1:0] 
        bf16_adder_1_a,bf16_adder_1_b,result_add_1_high;
logic [C_sign+C_EXP_ADD+C_FRAC_ADD_sum-1:0]         
        bf16_adder_2_a,bf16_adder_2_b,result_add_2_high;
logic [C_sign+C_EXP_EXP_in+C_FRAC_EXP_in-1:0]bf16_exp;
logic [C_sign+C_EXP_EXP_in+C_FRAC_EXP_out-1:0]result_exp;///exp

logic [C_sign+C_EXP_DIV_in+C_FRAC_MUL-1:0]div_or_mul_a,div_or_mul_b,div_or_mul_a1,div_or_mul_b1; ////
logic [C_sign+C_EXP_DIV_out+C_FRAC_DIV_out-1:0]div_result,div_result1; ///div
logic [C_sign+C_EXP_DIV_in+C_FRAC_MUL-1:0] mul_result_out,mul_result_out1;

logic [C_sign+C_EXP_SQRT+C_FRAC_SQRT_in-1:0]sqrt_input; ///sqrt in 10
logic [C_sign+C_EXP_SQRT+C_FRAC_SQRT_out-1:0]sqrt_output;/// out 11
logic mul,ACC,ACC_out_valid;    
logic compare,max_valid_out;
logic [15:0] MAX_bf16;
logic [BITWIDTH-1:0]DATA_X_buffer;  
logic [BITWIDTH-1:0]DATA_Y_buffer;   

 always_ff@(posedge clk) begin
 sqrt_input <= mul_result_out[(C_sign+C_EXP_DIV_in+C_FRAC_MUL-1)-:(C_sign+C_EXP_SQRT+C_FRAC_SQRT_in)];
 DATA_X_buffer <= DATA_X;   
 DATA_Y_buffer <= DATA_Y;   
 end
Directive_Interpreter #(
.C_FRAC_MUL(C_FRAC_MUL),
.C_sign(C_sign),
.C_EXP_ADD(C_EXP_ADD),
.C_FRAC_ADD(C_FRAC_ADD),
.C_FRAC_ADD_sum(C_FRAC_ADD_sum),
.C_EXP_EXP_in(C_EXP_EXP_in),
.C_FRAC_EXP_in(C_FRAC_EXP_in),
.C_FRAC_EXP_out(C_FRAC_EXP_out),
.C_EXP_SQRT(C_EXP_SQRT),
.C_FRAC_SQRT_out(C_FRAC_SQRT_out),
.C_EXP_DIV_in(C_EXP_DIV_in),
.C_FRAC_DIV_in(C_FRAC_DIV_in),
.C_EXP_DIV_out(C_EXP_DIV_out),
.C_FRAC_DIV_out(C_FRAC_DIV_out)
)Directive_Interpreter(
    .clk                      (clk),
    .rst                      (rst),
    .latch(latch),
    .gelu_sign(gelu_sign),
    .command(command),
    .command_4(command_4),
    .sum_command_buffer(sum_command_buffer),
    .ACC(ACC),
    .mul(mul),
    .DATA_X                   (DATA_X),
    .DATA_Y                   (DATA_Y),
    .result_add_1             (result_add_1_high),
    .result_add_2             (result_add_2_high),
    .mul_result_out          (mul_result_out),
    .result_exp               (result_exp),
    .result_div               (div_result),
    .result_div1               (div_result1),
    .result_sqrt              (sqrt_output),
    .MAX_bf16               (MAX_bf16),
    .ACC_out_valid(ACC_out_valid),
    .max_valid_out(max_valid_out),
    .compare(compare),
    .bf16_exp(bf16_exp),
    .bf16_adder_1_a           (bf16_adder_1_a),
    .bf16_adder_1_b           (bf16_adder_1_b),
    .bf16_adder_2_a           (bf16_adder_2_a),
   // .bf16_adder_2_b           (bf16_adder_2_b),
    .div_a                    (div_or_mul_a),
    .div_b                    (div_or_mul_b),
    .div_a1                    (div_or_mul_a1),
    .result                   (data_out),
    .result1                   (data_out1)
);
                                                                   


  exp_bf16 #(
.data_in_C_SIGN(1),
.data_in_C_EXP(8),
.data_in_C_MANT(C_FRAC_EXP_in),
.data_out_C_MANT(C_FRAC_EXP_out)
)exp_bf16(
   .clk(clk),
   .bf16_in_a(bf16_exp),
   .bf16_out(result_exp)
  );  

  bf16_adder #(
.C_sign(C_sign),
.C_EXP(C_EXP_ADD),
.C_FRAC(C_FRAC_ADD)
)bf16_adder_1(
   .clk(clk),
   .a(bf16_adder_1_a),
   .b(bf16_adder_1_b),
   .out(result_add_1_high)
     );
bf16_max_dual#(
    .DATA_NUM(384)           // 总数据量（偶数）
)bf16_max_dual (
   .clk(clk),
   .rst(rst),
   .valid_in(compare),     // 输入有效
   .data_a(DATA_X_buffer),       // 第一个输入
   .data_b(DATA_Y_buffer),       // 第二个输入
   .valid_out(max_valid_out),    // 输出有效
   .max_out(MAX_bf16)       // 最大值输出
);
   
   fp32_accumulator_768 fp32_accumulator_768 (
    .clk(clk),                // 系统时钟
    .rst(rst),              // 低电平复位
    .small_acc((command == 4'd6)),
    .start(ACC),              // 累加启动信号（高电平有效）
    .eps(eps),
    .data_in(bf16_adder_2_a),            // 待累加的FP32数据输入
    .data_valid(ACC),         
    .accum_result(result_add_2_high),   
    .result_valid(ACC_out_valid)      
);
   
   /*
 floating_point_1 bf16_adder_2(
   .aclk(clk),
   .s_axis_a_tdata(bf16_adder_2_a),
   .s_axis_a_tvalid         (1),
   .s_axis_b_tdata(bf16_adder_2_b),
   .s_axis_b_tvalid         (1),
   //.out(result_add_2_high),
 //  .m_axis_result_tvalid   (valid_out_reg),
   .m_axis_result_tdata    (result_add_2_high)
  // .compare_result(compare_result_2)
  );  */
  
  
  dual_div#(
.C_FRAC_MUL(C_FRAC_MUL),
.C_sign_in (C_sign),
.C_EXP_in (C_EXP_DIV_in),//Don't change it
.C_FRAC_in (C_FRAC_DIV_in),
.C_sign_out (C_sign),
.C_EXP_out (C_EXP_DIV_out),//Don't change it
.C_FRAC_out (C_FRAC_DIV_out)
) dual_div(
  .clk(clk),    
  .mul_use(mul),   
  .bf16_in_a(div_or_mul_a),
  .bf16_in_b(div_or_mul_b),  
  .bf16_in_a1(div_or_mul_a1),
  .mul_result_out(mul_result_out),
  .bf16_out(div_result),
  //.mul_result_out1(mul_result_out1),
  .bf16_out1(div_result1)
  );
 
  sqrt_bf16 #(
.C_sign(C_sign),
.C_EXP(C_EXP_SQRT),//Don't change it
.C_FRAC_in(C_FRAC_SQRT_in),
.C_FRAC_out(C_FRAC_SQRT_out)
)sqrt_bf16(
  .clk(clk),
  .bf16_in(sqrt_input),
  .bf16_out(sqrt_output)
  );  
 
endmodule
