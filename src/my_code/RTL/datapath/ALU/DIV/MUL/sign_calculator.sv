`timescale 1ns/1ps
module fpu_sign_calculator(
    input logic clk,
    input logic sign_a, sign_b,
    output logic sign_result,
    output logic sign_result_buffer
); 
     logic sign_result_P;
    logic sign_result_buffer1,sign_result_buffer2,sign_result_buffer3,sign_result_buffer4,sign_result_buffer5;
    assign sign_result = sign_a ^ sign_b; // ������
    always_ff@(posedge clk) begin
   // sign_result <= sign_a ^ sign_b;
    sign_result_P <= sign_result;///1
    sign_result_buffer1 <= sign_result_P;///2
    sign_result_buffer2 <= sign_result_buffer1;//3
    sign_result_buffer3 <= sign_result_buffer2;//4
    sign_result_buffer4 <= sign_result_buffer3;//5
    sign_result_buffer5 <= sign_result_buffer4;//6
    sign_result_buffer <= sign_result_buffer5;//7
    end
endmodule