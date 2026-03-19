`timescale 1ns/1ps
module exp_bf16#(
parameter data_in_C_SIGN = 1,
parameter data_in_C_EXP = 8,
parameter data_in_C_MANT = 7,
parameter data_out_C_MANT = 9,///only_change_it
parameter C_SIGN = 1,
parameter C_EXP = 8,
parameter C_MANT = 18///table_out_log2e
)(
input logic clk,
input logic [data_in_C_SIGN + data_in_C_EXP + data_in_C_MANT -1:0] bf16_in_a,
output logic [1+8+data_out_C_MANT-1:0] bf16_out
    );
   localparam look_up_table_width = 11;
   logic sign_pre,sign,sign_buffer,sign_buffer_1,sign_buffer_2,sign_buffer_3,sign_buffer_4;
   logic [C_SIGN+C_EXP+C_MANT-1:0] result,result_pipeline;
   logic [15:0] integer_part,integer_part_buffer,integer_part_buffer1,integer_part_buffer2,integer_part_buffer3;
   logic [C_SIGN+C_EXP+look_up_table_width:0] decimal_part,decimal_part_buffer;
   logic [look_up_table_width-1:0] addr_in;
   logic [7:0] exp,exp_end;
   logic [data_out_C_MANT-1:0] mantissa_out,mantissa_end;
   logic sub_able,special_overflow,/*sub_lookup_table,*/special,is_INF,is_INF_buffer,is_INF_buffer1,is_INF_buffer2,is_INF_buffer3,
   is_NAN,is_NAN_buffer,is_NAN_buffer1,is_NAN_buffer2,is_NAN_buffer3,
   special_buffer,special_buffer1,special_buffer2,special_buffer3,special_buffer4;
   assign sign_pre = bf16_in_a[data_in_C_SIGN + data_in_C_EXP + data_in_C_MANT -1];
  X_TIME_LOG2E#(
.data_in_C_SIGN(data_in_C_SIGN),
.data_in_C_EXP(data_in_C_EXP),
.data_in_C_MANT(data_in_C_MANT)
)X_TIME_LOG2E
  (
  .clk(clk),
  .bf16_in(bf16_in_a),
  .result(result)
  );
  always@(posedge clk) begin
  result_pipeline <= result;
  decimal_part_buffer <= decimal_part;
  integer_part_buffer <= integer_part;
  integer_part_buffer1 <= integer_part_buffer;
  integer_part_buffer2 <= integer_part_buffer1;
  integer_part_buffer3 <= integer_part_buffer2;
  
  special_buffer <= special;
  special_buffer1 <= special_buffer;
  special_buffer2 <= special_buffer1;
  special_buffer3 <= special_buffer2;
  special_buffer4 <= special_buffer3;
  
  is_INF_buffer <= is_INF;
  is_INF_buffer1 <= is_INF_buffer;
  is_INF_buffer2 <= is_INF_buffer1;
  is_INF_buffer3 <= is_INF_buffer2;

  is_NAN_buffer <= is_NAN;
  is_NAN_buffer1 <= is_NAN_buffer;
  is_NAN_buffer2 <= is_NAN_buffer1;
  is_NAN_buffer3 <= is_NAN_buffer2;
  sign <= sign_pre;
  sign_buffer <= sign;
  sign_buffer_1 <= sign_buffer;
  sign_buffer_2 <= sign_buffer_1;
  sign_buffer_3 <= sign_buffer_2;
  sign_buffer_4 <= sign_buffer_3;
  end
  
  bf_to_int_frac_splitter#(
  .C_SIGN(C_SIGN),
  .C_EXP(C_EXP),
  .C_MANT(C_MANT)
  ) bf_to_int_frac_splitter(
  .bf_in(result),
  .special(special),
  .is_NAN(is_NAN),
  .is_INF(is_INF),
  .integer_part(integer_part),
  .decimal_part(decimal_part)
  );
   
   ////e^f-decimal
   e_to_the_power_of_f_decimal#(
   .look_up_table_width(look_up_table_width),
   .C_SIGN(C_SIGN),
   .C_EXP(C_EXP),
   .bf16_MANT(data_out_C_MANT)
   )e_to_the_power_of_f_decimal(
   .clk(clk),
   .decimal_part(decimal_part_buffer),
   //.sub_lookup_table(sub_lookup_table),
   .sub_able(sub_able),
   .mantissa_out(mantissa_out)
   );   

   integer_to_binary#(
  .C_SIGN(C_SIGN),
  .C_EXP(C_EXP),
  .C_MANT(C_MANT)
  )integer_to_binary(
   .clk(clk),
  // .sub_lookup_table(sub_lookup_table),
   .sub_able(sub_able),
   .sign(sign_buffer_4),
   .integer_part(integer_part_buffer2),
   .special_overflow(special_overflow),
   .exp(exp)
   );

   Normalization #(
   .data_out_C_MANT(data_out_C_MANT)
   )Normalization(
   .clk(clk),
   .sign(sign_buffer_4),
   .special(special_buffer3),
   .special_overflow(special_overflow),
   .is_INF(is_INF_buffer3),
   .is_NAN(is_NAN_buffer3),
   .exp(exp),
   .mantissa(mantissa_out),
   .exp_end(exp_end),
   .mantissa_end(mantissa_end)
   );
  assign bf16_out = {1'b0,exp_end,mantissa_end};
    
 
endmodule
