`timescale 1ns/1ps
module fpu_special_case_handler#(
parameter C_SIGN = 1, 
parameter C_EXP = 8,
parameter C_MANT = 7
)( 
    input logic clk,
    input logic a_is_zero, b_is_zero,
    input logic a_is_inf, b_is_inf,
    input logic a_is_nan, b_is_nan,
    input logic sign_result,
   // output logic special,
    output logic [C_SIGN+C_EXP+C_MANT-1:0] special_result,
    output logic is_special_case
);
logic sign_result_buffer;
logic special;
logic a_is_inf_buffer,b_is_inf_buffer,a_is_zero_buffer,b_is_zero_buffer;
logic is_special_case_pre,is_special_case_buffer1,is_special_case_buffer2,is_special_case_buffer3,is_special_case_buffer4,is_special_case_buffer5;
logic [C_SIGN+C_EXP+C_MANT-1:0] special_result_pre,special_result_buffer1,special_result_buffer2,special_result_buffer3,special_result_buffer4,special_result_buffer5;
always_ff@(posedge clk) begin
sign_result_buffer <= sign_result;
//special_result_buffer1 <= special_result_pre;///2
special_result_buffer2 <= special_result_buffer1;//3
special_result_buffer3 <= special_result_buffer2;//4
special_result_buffer4 <= special_result_buffer3;//5
special_result_buffer5 <= special_result_buffer4;//6
special_result <= special_result_buffer5;//7

//is_special_case_buffer1 <= is_special_case_pre;///2
is_special_case_buffer2 <= is_special_case_buffer1;//3
is_special_case_buffer3 <= is_special_case_buffer2;//4
is_special_case_buffer4 <= is_special_case_buffer3;//5
is_special_case_buffer5 <= is_special_case_buffer4;//6
is_special_case <= is_special_case_buffer5;//7

a_is_inf_buffer <= a_is_inf;
b_is_inf_buffer <= b_is_inf;
a_is_zero_buffer <= a_is_zero;
b_is_zero_buffer <= b_is_zero;
end
    always_ff @(posedge clk) begin
        is_special_case_pre <= 1'b0;
        // NaN�������ȼ����
        special <= 1'b0;
        if (a_is_nan || b_is_nan) begin
            is_special_case_pre <= 1'b1;
            special_result_pre <= {1'b1,{C_EXP{1'b1}},{(7){1'b1}},{(C_MANT-7){1'b0}}};//1'b1,{(C_MANT-1){1'b1}}};//16'h7FC0; // ����NaN
            special <= 1'b1;
        end
        // ����� �� 0 = NaN
        else if ((a_is_inf && b_is_zero) || (b_is_inf && a_is_zero)) begin
            is_special_case_pre <= 1'b1;
            special_result_pre <= {1'b1,{C_EXP{1'b1}},{(7){1'b1}},{(C_MANT-7){1'b0}}};///16'h7FC0; // ����NaN
             special <= 1'b1;
        end end
        
    always_ff@(posedge clk) begin
    special_result_buffer1 <= 0;
    is_special_case_buffer1 <= 0;
        if(special) begin
        special_result_buffer1 <= special_result_pre;
        is_special_case_buffer1 <= is_special_case_pre;
        end
        else if (a_is_inf_buffer || b_is_inf_buffer) begin
            is_special_case_buffer1 <= 1'b1;
            special_result_buffer1 <= {sign_result_buffer,{C_EXP{1'b1}},{(C_MANT){1'b0}}}; // inf
        end
        // �� �� �κ��� = ��
        else if (a_is_zero_buffer || b_is_zero_buffer) begin
            is_special_case_buffer1 <= 1'b1;
            special_result_buffer1 <= {sign_result_buffer,'0};//16'h0000;
        end 
    end 
endmodule