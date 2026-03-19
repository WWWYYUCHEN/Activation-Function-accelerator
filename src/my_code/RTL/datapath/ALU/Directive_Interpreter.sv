`timescale 1ns/1ps
import Config_pkg::*;
module Directive_Interpreter#(
parameter COLS  = 2,
parameter WIDTH = 16,
parameter C_sign = 1,
parameter C_FRAC_MUL = 14,
parameter C_EXP_ADD = 8,
parameter C_FRAC_ADD = 10,
parameter C_FRAC_ADD_sum = 23,
parameter C_EXP_EXP_in = 8,
parameter C_FRAC_EXP_in = 7,
parameter C_FRAC_EXP_out = 9,
parameter C_EXP_SQRT = 8,
parameter C_FRAC_SQRT_out = 9,
parameter C_EXP_DIV_in = 8,
parameter C_FRAC_DIV_in = 9,
parameter C_EXP_DIV_out = 8,
parameter C_FRAC_DIV_out = 7
)(
input logic clk,
input logic rst,
(*MAX_FANOUT=40*)input logic gelu_sign,
input logic latch,
(*MAX_FANOUT=20*) input logic [3:0]command,   
(*MAX_FANOUT=90*) input logic [20:0] command_4,            
(*MAX_FANOUT=90*) input logic [26:0] sum_command_buffer,                                                                          
///result
//input logic mul_or_add,
input logic [WIDTH-1:0]DATA_X,         
input logic [WIDTH-1:0]DATA_Y,    
input logic [C_sign + C_EXP_ADD + C_FRAC_ADD-1:0]result_add_1,
input logic [C_sign + C_EXP_ADD + C_FRAC_ADD_sum-1:0]result_add_2,                     
input logic [C_sign+C_EXP_DIV_in+C_FRAC_MUL-1:0] mul_result_out,/////11      
input logic [C_sign+C_EXP_EXP_in+C_FRAC_EXP_out-1:0]result_exp,                          
input logic [C_sign+C_EXP_DIV_out+C_FRAC_DIV_out-1:0]result_div,result_div1,               
input logic [C_sign+C_EXP_SQRT+C_FRAC_SQRT_out-1:0]result_sqrt,   
input logic [15:0] MAX_bf16,
input logic max_valid_out,
input logic ACC_out_valid,
output logic compare,ACC,
output logic mul,
(*MAX_FANOUT=10*) output logic [C_sign+C_EXP_ADD+C_FRAC_ADD-1:0] 
bf16_adder_1_a,
bf16_adder_1_b,
(*MAX_FANOUT=10*) output logic [C_sign+C_EXP_ADD+C_FRAC_ADD_sum-1:0] 
bf16_adder_2_a,
bf16_adder_2_b,
output logic [C_sign+C_EXP_EXP_in+C_FRAC_EXP_in-1:0] 
bf16_exp,
(*MAX_FANOUT=40*) output logic [C_sign+C_EXP_DIV_in+C_FRAC_MUL-1:0] 
div_a,div_b,div_a1,
output logic [BITWIDTH-1:0]result,result1 
    );
integer i;
//00111010101010101010101010101011
localparam logic [C_sign+C_EXP_DIV_in+C_FRAC_MUL-1:0] DSIZE_CONST = 25'b0011101010101010101010101;//10101;
logic [15:0] DATA_X_1640;
logic [WIDTH-1:0]NEG_Softmax_max;
logic [WIDTH-1:0]Softmax_max,Softmax_max_buffer;
(*use_dsp = "yes"*) logic [C_sign+C_EXP_DIV_out+C_FRAC_MUL-1:0]u_i,u_i_buffer;
logic [C_sign+C_EXP_SQRT+C_FRAC_SQRT_out-1:0] rms_i_or_Sigma,rms_i_or_Sigma_buffer;
logic [C_sign + C_EXP_ADD + C_FRAC_ADD_sum-1:0] sum_exp_Softmax_max,sum_exp_Softmax_max_buffer;
logic [C_sign+C_EXP_ADD+C_FRAC_ADD-1:0] result_add_1_p;
logic [C_sign+C_EXP_ADD+C_FRAC_ADD_sum-1:0] result_add_2_p;
logic [C_sign+C_EXP_EXP_in+C_FRAC_EXP_out-1:0]
result_exp_p1;
logic [C_sign+C_EXP_DIV_out+C_FRAC_DIV_out-1:0]
result_div_p1,result_div1_p1;
logic [C_sign+C_EXP_SQRT+C_FRAC_SQRT_out-1:0]
result_sqrt_p1;
logic [C_sign+C_EXP_DIV_in+C_FRAC_MUL-1:0] mul_result_out_p1;
logic [C_sign+C_EXP_DIV_in+23-1:0]input_high_result1,input_high_result1_next;
logic [15:0]output_low_result1,output_low_result1_buffer; 
logic ACC_out_valid_buffer;
assign NEG_Softmax_max = {~Softmax_max[15],Softmax_max[14:0]};
 
fp32_to_bf16 fp32_to_bf16 (
    .fp32(input_high_result1),
    .bf16(output_low_result1)
);
 
always_ff@(posedge clk) begin
ACC_out_valid_buffer <= ACC_out_valid;
result_add_1_p <= result_add_1;
result_add_2_p <= result_add_2;
///{result_add_2_p[7:1]} <= result_add_2_p[6:0];
result_exp_p1          <= result_exp;
result_div_p1          <= result_div;
result_div1_p1        <= result_div1;
result_sqrt_p1         <= result_sqrt;
mul_result_out_p1 <= mul_result_out;
//mul_result_out1_p1 <= mul_result_out1;
Softmax_max_buffer <= Softmax_max;
u_i_buffer <= u_i ;//+ u_i[6];
rms_i_or_Sigma_buffer <= rms_i_or_Sigma;
sum_exp_Softmax_max_buffer <= sum_exp_Softmax_max;

end 
logic ACC_next;
logic [15:0]gelu_special_result;   
logic special_sign;
logic mul_next;
logic [C_sign+C_EXP_ADD+C_FRAC_ADD-1:0] 
bf16_adder_1_a_next,
bf16_adder_1_b_next;
logic [C_sign+C_EXP_ADD+C_FRAC_ADD_sum-1:0] 
bf16_adder_2_a_next,
bf16_adder_2_b_next;
logic [C_sign+C_EXP_EXP_in+C_FRAC_EXP_in-1:0] 
bf16_exp_next;
logic [C_sign+C_EXP_DIV_in+C_FRAC_MUL-1:0] 
div_a_next,div_b_next,div_a1_next,div_b1_next;
logic [BITWIDTH-1:0]result_next,result_next1;

always_ff @(posedge clk) begin
if(latch) begin
u_i <= u_i;
end else if (command == 4'd7)            // ���� 4'd7 ����
u_i <= mul_result_out_p1;      // дһ��
else begin
u_i <= 0;      // дһ��
end
if (max_valid_out)            // ���� 4'd7 ����
Softmax_max <= MAX_bf16;
if (ACC_out_valid_buffer)            // ���� 4'd7 ����
sum_exp_Softmax_max <= result_add_2_p; ///result_add_2_p[0]     // дһ��
if (command == 4'd7)            // ���� 4'd7 ����
rms_i_or_Sigma <= result_sqrt_p1;      // дһ��
end

 gelu gelu(
.clk(clk),
.gelu_sign(gelu_sign),
.bf16_in(DATA_X),
.special_sign(special_sign),
.bf16_out(DATA_X_1640),
.end_bf16_out(gelu_special_result)
    );
//assign   bf16_adder_2_a = bf16_adder_2_a_next;
//assign   bf16_adder_2_b = bf16_adder_2_b_next;
always_ff @(posedge clk) begin
        ACC <= ACC_next;
        input_high_result1 <= input_high_result1_next;
        bf16_adder_1_a <= bf16_adder_1_a_next;
        bf16_adder_1_b <= bf16_adder_1_b_next;
        bf16_adder_2_a <= bf16_adder_2_a_next;
        bf16_exp <= bf16_exp_next;
        div_a <= div_a_next;
        div_b <= div_b_next;
        div_a1 <= div_a1_next;
        mul <= mul_next;
        result <= result_next;
        result1 <= result_next1;
        output_low_result1_buffer <= output_low_result1;
end

assign input_high_result1_next = (command==4'd15)?{mul_result_out_p1,{(23-C_FRAC_MUL){1'b0}}}:{result_add_1_p,{(23-C_FRAC_ADD){1'b0}}};

always_comb begin   
    bf16_adder_1_a_next = {DATA_X,{(C_FRAC_ADD-7){1'b0}}};
    bf16_adder_1_b_next = 0;
    bf16_adder_2_a_next = {DATA_Y,{(C_FRAC_ADD_sum-7){1'b0}}};
  //  bf16_adder_2_b_next = 0;
    bf16_exp_next = result_add_1_p[(C_sign+C_EXP_ADD+C_FRAC_ADD-1)-:C_sign+C_EXP_EXP_in+C_FRAC_EXP_in];//0;
    div_a_next = {DATA_Y, {(C_FRAC_MUL-7){1'b0}}};
    div_b_next = 0;//{DATA_X, {(C_FRAC_MUL-7){1'b0}}};
    div_a1_next = {DATA_Y, {(C_FRAC_MUL-7){1'b0}}};
    ACC_next = 0;
    mul_next = 0;
    result_next ={result_div_p1};
    result_next1 ={result_div1_p1};
    compare = 0;
    case(command) 
        4'd1:begin
            compare = 1;   
        end
        4'd4: begin////yes
        ///bf16_adder_1_a_next = {DATA_X,{(C_FRAC_ADD-7){1'b0}}};
            bf16_adder_1_b_next = {NEG_Softmax_max,{(C_FRAC_ADD-7){1'b0}}};
        ///bf16_exp_next = result_add_1_p[(C_sign+C_EXP_ADD+C_FRAC_ADD-1)-:C_sign+C_EXP_EXP_in+C_FRAC_EXP_in];
            result_next =result_exp_p1[(C_sign+C_EXP_EXP_in+C_FRAC_EXP_out-1)-:16];
            result_next1 =result_exp_p1[(C_sign+C_EXP_EXP_in+C_FRAC_EXP_out-1)-:16];
            bf16_adder_2_a_next ={result_exp_p1,{(C_FRAC_ADD_sum-C_FRAC_EXP_out){1'b0}}};  
            ACC_next = command_4[19];
            end 
        4'd5: begin 
            div_a_next = {DATA_X, {(C_FRAC_MUL-7){1'b0}}};
        // div_a1_next = {DATA_Y, {(C_FRAC_MUL-7){1'b0}}};
            div_b_next = {sum_exp_Softmax_max_buffer[(C_sign + C_EXP_ADD + C_FRAC_ADD_sum-1)-:(C_sign+C_EXP_DIV_in+C_FRAC_MUL)]};////// 14->11
        ///result_next ={result_div_p1};
        ///result_next1 ={result_div1_p1};
        end
        4'd6: begin
        ///bf16_adder_1_a_next = {DATA_X,{(C_FRAC_ADD-7){1'b0}}};
            bf16_adder_1_b_next = {DATA_Y,{(C_FRAC_ADD-7){1'b0}}};
            bf16_adder_2_a_next = {result_add_1_p,{(C_FRAC_ADD_sum-C_FRAC_ADD){1'b0}}};
            ACC_next = command_4[7];
        end
        4'd7: begin
            mul_next = 1;
            div_a_next = sum_exp_Softmax_max[(C_sign+C_EXP_ADD+C_FRAC_ADD_sum-1)-:(C_sign+C_EXP_DIV_in+C_FRAC_MUL)] ;///whether can_full
            div_b_next = DSIZE_CONST;
        end
        4'd8: begin
            mul_next = 1;
        ///bf16_adder_1_a_next = {DATA_X,{(C_FRAC_ADD-7){1'b0}}};
            bf16_adder_1_b_next = 
            {~u_i_buffer[C_sign+8+C_FRAC_MUL-1], 
            u_i_buffer[(C_sign+8+C_FRAC_MUL-2)-:(C_sign+8+C_FRAC_ADD-1)]/*,{(C_FRAC_ADD-C_FRAC_MUL){1'b0}}*/}; 
            result_next =result_add_1_p[(C_sign+C_EXP_ADD+C_FRAC_ADD-1)-:16];
            result_next1 =result_add_1_p[(C_sign+C_EXP_ADD+C_FRAC_ADD-1)-:16];
            div_a_next = {result_add_1_p/*[(C_sign+C_EXP_ADD+C_FRAC_ADD-1)-:(C_sign+C_EXP_DIV_in+C_FRAC_MUL)]*/ ,{(C_FRAC_MUL-C_FRAC_ADD){1'b0}}};
            div_b_next = {result_add_1_p/*[(C_sign+C_EXP_ADD+C_FRAC_ADD-1)-:(C_sign+C_EXP_DIV_in+C_FRAC_MUL)]*/, {(C_FRAC_MUL-C_FRAC_ADD){1'b0}}};///16->11
            bf16_adder_2_a_next = {mul_result_out_p1,{(C_FRAC_ADD_sum-C_FRAC_MUL){1'b0}}};//mul_result_out_p1[(24)-:C_sign + C_EXP_ADD + C_FRAC_ADD_sum] : 'd0;
            ACC_next = command_4[17];
        end       
        
        4'd11: begin
            div_a_next = {DATA_X, {(C_FRAC_MUL-7){1'b0}}};
        ///div_a1_next = {DATA_Y, {(C_FRAC_MUL-7){1'b0}}};
            div_b_next = {rms_i_or_Sigma_buffer,{(C_FRAC_MUL-C_FRAC_SQRT_out){1'b0}}};
        ///result_next ={result_div_p1};
        ///result_next1 ={result_div1_p1};
        end
        4'd13: begin
            bf16_exp_next = gelu_sign ?{DATA_X_1640, {(C_FRAC_EXP_in-7){1'b0}}}:
            {~DATA_X[15], DATA_X[14:0], {(C_FRAC_EXP_in-7){1'b0}}};
            bf16_adder_1_a_next = {result_exp_p1,{(C_FRAC_ADD-C_FRAC_EXP_out){1'b0}}};//+result_exp_p1[(C_sign+C_EXP_EXP_in+C_FRAC_EXP_out-1)-16]};//, {(C_FRAC_ADD_sum-C_FRAC_EXP_out){1'b0}}};
            bf16_adder_1_b_next = {16'h3f80,{(C_FRAC_ADD-7){1'b0}}};
            div_b_next = {result_add_1_p/*[(C_sign+C_EXP_ADD+C_FRAC_ADD-1)-:(C_sign+C_EXP_DIV_in+C_FRAC_MUL)]*/,{(C_FRAC_MUL-C_FRAC_ADD){1'b0}}};
            if(special_sign) begin
            result_next = gelu_special_result;
            end
        end
        4'd14,4'd15: begin
            mul_next = 1;
            bf16_adder_1_b_next = {DATA_Y, {(C_FRAC_ADD-7){1'b0}}};
            div_b_next = {DATA_X, {(C_FRAC_MUL-7){1'b0}}};
            result_next = {output_low_result1_buffer};
        end
    endcase
end 

endmodule
