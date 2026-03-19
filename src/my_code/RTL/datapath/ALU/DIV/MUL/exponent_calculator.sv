`timescale 1ns/1ps
(*use_dsp = "no"*)
module fpu_exponent_calculator#(
parameter C_SIGN = 1, 
parameter C_EXP = 8,
parameter C_MANT = 11
)(
    input logic clk,
    input [C_EXP-1:0] exp_a, exp_b,
    input  normalizing_shift,
    input a_not_normal,b_not_normal,////1
    input logic   [2*C_MANT+1:0] mantissa_product_no,///3
    output logic [2*C_MANT+1+C_EXP:0] mantissa_product,///7
    //input logic  is_special_case,
    input logic  [$clog2(C_MANT+2)-1:0] mantissa_shift_right_able,///3
    input logic  normalizing_shift_next,
    
   //(*use_dsp = "yes"*)
    output reg [C_EXP:0] exp_result_real,
    input logic special,
    output reg overflow, underflow
);  
    logic [C_EXP-1:0] exp_a_buffer, exp_b_buffer;
    logic [$clog2(C_MANT+2)-1:0] mantissa_shift_right_able_buffer;
    logic [2*C_MANT+1:0] mantissa_product_no_buffer,mantissa_product_no_buffer_1,mantissa_product_no_buffer_2;
    (*use_dsp = "yes"*)
    logic [2*C_MANT+1+C_EXP:0] mantissa_product_comb;
    logic [2*C_MANT+2:0] mantissa_product_comb1,mantissa_product_comb1_buffer;
    
    logic [C_EXP:0] exp_result,exp_result_comb,exp_result_comb1,exp_result_comb1_buffer,exp_result_comb1_buffer1;
    logic [C_EXP:0] exp_result_sum_mantissa_add,exp_result_sum_add,
    exp_result_sum_mantissa_add_buffer,exp_result_sum_add_buffer,
    exp_result_sum_mantissa_add_buffer_1,exp_result_sum_mantissa_add_buffer_2;
    (*use_dsp = "yes"*)
    logic [C_EXP:0] exp,exp_buffer,exp_pre;
    logic [C_EXP:0] exp_sum,
    exp_sum_buffer;
    
    logic [C_EXP:0] exp_sum_normal,
    exp_sum_normal_buffer,exp_sum_normal_buffer_1,exp_sum_normal_buffer_2;
    
    logic not_normal,not_normal_p1,not_normal_p2;
    logic shift_right,shift_right_buffer;
    logic choose_1,choose_2,choose_1_buffer,choose_2_buffer;
    logic [$clog2(C_MANT+1)-1:0] shift_left,shift_left_buffer;
    logic [3:0] shift_right_num,shift_right_num_buffer;
    assign choose_1 = (|(mantissa_product_no[(2*C_MANT+1)-:2])) && (~(|exp_sum_normal));
    assign choose_2 = (~|(mantissa_product_no[(2*C_MANT+1)-:2])) && (~(|exp_sum_normal));
    assign not_normal = (a_not_normal||b_not_normal);   
     
    assign exp_pre = exp_a_buffer + exp_b_buffer -7'd127;///1
    always_ff@(posedge clk) begin
    exp <= exp_pre; ///2
    exp_buffer <= exp;///3
    exp_a_buffer <= exp_a;///1
    exp_b_buffer <= exp_b;///1
    not_normal_p1 <= not_normal;///2
    not_normal_p2 <= not_normal_p1;///3
    end
    assign exp_sum = exp_buffer + normalizing_shift;  ///3   //exp -7'd127 + normalizing_shift;   
    assign exp_sum_normal = exp_sum + (not_normal_p2&&(|(exp_sum)));  ///3
    
    assign exp_result_sum_mantissa_add_buffer = exp_sum_buffer + mantissa_shift_right_able_buffer; ///4
    assign exp_result_sum_add_buffer = exp_sum_normal_buffer + mantissa_shift_right_able_buffer;///4
 
    assign exp_result_real = exp_result + normalizing_shift_next ;///7
    
    assign shift_right = (~(not_normal_p2))||(exp_sum[8]);///3
    
    always_ff@(posedge clk) begin
    mantissa_shift_right_able_buffer <= mantissa_shift_right_able;///4
    mantissa_product_no_buffer <= mantissa_product_no;///4
    mantissa_product_no_buffer_1 <= mantissa_product_no_buffer;////5
    mantissa_product_no_buffer_2 <= mantissa_product_no_buffer_1;///6
    exp_sum_buffer <= exp_sum;///4
    exp_sum_normal_buffer <= exp_sum_normal;///4
    exp_sum_normal_buffer_1 <= exp_sum_normal_buffer;///5
    exp_sum_normal_buffer_2 <= exp_sum_normal_buffer_1;///6
    choose_1_buffer <= choose_1;///4
    choose_2_buffer <= choose_2;///4
    shift_right_buffer <= shift_right;///4
    shift_left_buffer <= shift_left;///5
    shift_right_num_buffer <= shift_right_num;///6
    end
 
    always_ff@(posedge clk) begin
    mantissa_product <= mantissa_product_comb;///7
    exp_result <= exp_result_comb;///7
    mantissa_product_comb1_buffer <= mantissa_product_comb1;///6
    exp_result_comb1_buffer <= exp_result_comb1;///5
    exp_result_comb1_buffer1 <= exp_result_comb1_buffer;///6
    exp_result_sum_mantissa_add_buffer_1 <= exp_result_sum_mantissa_add_buffer;///5
    exp_result_sum_mantissa_add_buffer_2 <= exp_result_sum_mantissa_add_buffer_1;///6
    end
    assign shift_right_num = (~(exp_sum_normal_buffer_1) + 2'b10);///5
    assign overflow = ((exp_result_real[8] && !exp_result_real[7])||(exp_result_real == 9'b011111111));                         
    assign underflow = (exp_result_real[8] && exp_result_real[7]);     
    assign mantissa_product_comb1 = {1'b0,mantissa_product_no_buffer_1} << shift_left_buffer;///5
    always_comb begin/////4
        exp_result_comb1 = 9'd0;      
        shift_left = '0; 
        if(choose_1_buffer) begin//stage 2
        if((~shift_right_buffer)) begin
        shift_left = 'd1;
        exp_result_comb1 = 9'd1;
        end end
        else if(choose_2_buffer) begin //stage 2
        if((~exp_sum_buffer[8])) begin
        shift_left = 'd1;
        end end 
        else if(exp_result_sum_add_buffer>(C_MANT+1)) begin//stage 2
        //mantissa_product_comb1 = {mantissa_product_no_buffer,1'd0} << (C_MANT+1-mantissa_shift_right_able_buffer);
        shift_left = (C_MANT+2)-mantissa_shift_right_able_buffer;
        exp_result_comb1 = exp_result_sum_add_buffer - (C_MANT+1);    
        end 
        else begin //stage 2
        shift_left = (exp_sum_normal_buffer[$clog2(C_MANT+1)-1:0]-|(exp_sum_normal_buffer[$clog2(C_MANT+1)-1:0]))+1;   
        end end 
    
    
    always_comb begin///6
        if(|(~exp_sum_normal_buffer_2[8:7])) begin
        exp_result_comb = exp_result_comb1_buffer1;
        mantissa_product_comb = {mantissa_product_comb1_buffer,7'd0};
        end else if(exp_result_sum_mantissa_add_buffer_2[8]) begin
        exp_result_comb = exp_result_sum_mantissa_add_buffer_2;  
        mantissa_product_comb = {mantissa_product_no_buffer_2,8'b0};
        end else begin
        mantissa_product_comb = {mantissa_product_no_buffer_2,8'd0}>>shift_right_num_buffer;//(~(exp_sum_normal_buffer_1) + 2'b10);
        exp_result_comb = 9'd0;        
        end end //end //end
endmodule
/*
    always_comb begin
        mantissa_product_comb1 = '0;
        exp_result_comb1 = 9'd0;       
       // if(|(~exp_sum_normal_buffer[8:7])) begin//stage 1
        if(choose_1_buffer) begin//stage 2
        if(shift_right_buffer) begin //stage 3
        mantissa_product_comb1 = {1'b0,mantissa_product_no_buffer};//,7'b0};
        exp_result_comb1 = 9'd0;
        end else  begin
        mantissa_product_comb1 = {mantissa_product_no_buffer,1'b0};//,8'b0};
        exp_result_comb1 = 9'd1;
        end end
        else if(choose_2_buffer) begin //stage 2
        if(exp_sum_buffer[8]) begin //stage 3
        mantissa_product_comb1 = {1'b0,mantissa_product_no_buffer};//,7'b0};
        end else begin
        mantissa_product_comb1 = {mantissa_product_no_buffer,1'b0};//,8'b0};
        end 
        exp_result_comb1 = 9'd0;
        end 
        
        else if(exp_result_sum_add_buffer>(C_MANT+1)) begin//stage 2
        mantissa_product_comb1 = {mantissa_product_no_buffer,1'd0} << (C_MANT+1-mantissa_shift_right_able_buffer);
        exp_result_comb1 = exp_result_sum_add_buffer - (C_MANT+1);    
        end 
        else begin //stage 2
        mantissa_product_comb1 = {mantissa_product_no_buffer,1'd0} << (exp_sum_normal_buffer[$clog2(C_MANT+1)-1:0]-|(exp_sum_normal_buffer[$clog2(C_MANT+1)-1:0]));
        exp_result_comb1 = 9'd0;       
        end end 

*/
/*
        exp_result_comb1 = 9'd0;       
        if(choose_1_buffer) begin//stage 2
        if(shift_right_buffer) begin //stage 3
        //mantissa_product_comb1 = {1'b0,mantissa_product_no_buffer};//,7'b0};
        shift_left = 'd0;
        end else  begin
        //mantissa_product_comb1 = {mantissa_product_no_buffer,1'b0};//,8'b0};
        shift_left = 'd1;
        exp_result_comb1 = 9'd1;
        end end
        else if(choose_2_buffer) begin //stage 2
        if(exp_sum_buffer[8]) begin //stage 3
        shift_left = 'd0;
        end else begin
        shift_left = 'd1;
        end 
       // exp_result_comb1 = 9'd0;
        end 


*/