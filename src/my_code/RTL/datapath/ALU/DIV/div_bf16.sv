`timescale 1ns/1ps
(*use_dsp = "no"*)
module div_bf16#(
C_FRAC_MUL = 16,
C_sign_in = 1,
C_EXP_in = 8,//Don't change it
C_FRAC_in = 10,
C_sign_out = 1,
C_EXP_out = 8,//Don't change it
C_FRAC_out = 7
)(
input logic clk,
//input logic rst,
input logic mul_use,
input logic [C_sign_in+C_EXP_in+C_FRAC_MUL-1:0]bf16_in_a,
input logic [C_sign_in+C_EXP_in+C_FRAC_MUL-1:0]bf16_in_b,
output logic [C_FRAC_in-1:0] Frac_b_shift_buffer,
input logic [C_FRAC_MUL-1:0] lookup_table_frac,
output logic [C_sign_in+C_EXP_in+C_FRAC_MUL-1:0]mul_result_out,///7
output logic [C_sign_out + C_EXP_out + C_FRAC_out -1:0]bf16_out  ///11
    );
   logic NAN_sign;
   logic [C_sign_in+C_EXP_in+C_FRAC_MUL-1:0] bf16_in_a_P1,bf16_in_b_P1;
   logic [C_sign_in + C_EXP_in + C_FRAC_in -1:0] bf16_ina,bf16_inb;
   logic [C_sign_in + C_EXP_in + C_FRAC_in -1:0] bf16_in_a_buffer,bf16_in_b_buffer,bf16_in_a_buffer1,bf16_in_b_buffer1,bf16_in_a_buffer2,bf16_in_b_buffer2;
   logic [1:0]n_result_pre,n_result,n_result_buffer,n_result_buffer_1,n_result_buffer_2,n_result_buffer_3,n_result_buffer_4,n_result_buffer_5,n_result_buffer_6,
   n_result_buffer_7,n_result_buffer_8,n_result_buffer_9,n_result_buffer_10;
   logic [C_FRAC_MUL-1:0] lookup_table_frac_buffer;
   
   logic [C_EXP_in-1:0]E_a,E_b;
   logic [C_FRAC_in-1:0]Frac_a,Frac_b;
  //logic a_not_normal,b_not_normal;
   logic [C_FRAC_in-1:0]Frac_a_shift_buffer,Frac_a_shift_buffer1,Frac_a_shift_buffer2;
   logic [C_FRAC_in-1:0]Frac_b_shift/*,Frac_b_shift_buffer*/;
   logic carry,carry_buffer;
   logic sub_one,sub_one_buffer;
   logic [C_EXP_in-1:0]Eo,Eo_buffer,Eo_buffer1,Eo_buffer1_pre,Eo_buffer2;
   
   //(*use_dsp = "yes"*)
   (*use_dsp = "yes"*) logic [C_EXP_in-1:0]Eo_ppp;
   logic [C_EXP_in-1:0]result_exp,result_exp_buffer;
   (*use_dsp = "yes"*)
   logic [C_EXP_in:0] final_exp,final_exp_buffer;
   logic [C_sign_in+C_EXP_out+C_FRAC_MUL-1:0] mul_result,mul_result_buffer,mul_result_buffer1;
   logic [C_sign_in+C_EXP_in+C_FRAC_MUL-1:0] mul_in_a,mul_in_b;
   logic result_sign,result_sign_buffer1,result_sign_buffer2,result_sign_buffer3,result_sign_buffer4,
   result_sign_buffer5,result_sign_buffer6,result_sign_buffer7,result_sign_buffer8,
   result_sign_buffer9,result_sign_buffer10,result_sign_buffer11,result_sign_buffer12,
   result_sign_buffer13,result_sign_buffer14,result_sign_buffer15;
   logic [C_EXP_out-1:0]out_exp,out_exp_pre,out_exp_buffer;///
   logic [C_FRAC_out-1:0]out_frac;///
   logic [C_FRAC_MUL-1:0] out_frac_pre,out_frac_buffer;///14 + 10
   (*use_dsp = "yes"*) logic [1:0]right_carry,right_carry_buffer;///yes
   logic is_INF_a,is_INF_b;
   logic is_zero_a,is_zero_b;
   logic is_NAN_a,is_NAN_b;
   logic is_INF_a_stage1, is_INF_b_stage1;
   logic is_zero_a_stage1, is_zero_b_stage1;
   logic is_NAN_a_stage1, is_NAN_b_stage1;
   
   logic is_INF_a_stage2, is_INF_b_stage2;
   logic is_zero_a_stage2, is_zero_b_stage2;
   logic is_NAN_a_stage2, is_NAN_b_stage2;
   
   logic is_INF_a_stage3, is_INF_b_stage3;
   logic is_zero_a_stage3, is_zero_b_stage3;
   logic is_NAN_a_stage3, is_NAN_b_stage3;
   
   logic is_INF_a_stage4, is_INF_b_stage4;
   logic is_zero_a_stage4, is_zero_b_stage4;
   logic is_NAN_a_stage4, is_NAN_b_stage4;
   
   logic is_INF_a_stage5, is_INF_b_stage5;
   logic is_zero_a_stage5, is_zero_b_stage5;
   logic is_NAN_a_stage5, is_NAN_b_stage5;
   
   logic is_INF_a_stage6, is_INF_b_stage6;
   logic is_zero_a_stage6, is_zero_b_stage6;
   logic is_NAN_a_stage6, is_NAN_b_stage6;
   
   logic is_INF_a_stage7, is_INF_b_stage7;
   logic is_zero_a_stage7, is_zero_b_stage7;
   logic is_NAN_a_stage7, is_NAN_b_stage7;
   logic is_INF_a_stage8, is_INF_b_stage8;
   logic is_zero_a_stage8, is_zero_b_stage8;
   logic is_NAN_a_stage8, is_NAN_b_stage8;
   logic is_INF_a_stage9, is_INF_b_stage9;
   logic is_zero_a_stage9, is_zero_b_stage9;
   logic is_NAN_a_stage9, is_NAN_b_stage9;
   logic is_INF_a_stage10, is_INF_b_stage10;
   logic is_zero_a_stage10, is_zero_b_stage10;
   logic is_NAN_a_stage10, is_NAN_b_stage10;
  /* logic is_INF_a_stage11, is_INF_b_stage11;
   logic is_zero_a_stage11, is_zero_b_stage11;
   logic is_NAN_a_stage11, is_NAN_b_stage11;
   logic is_INF_a_stage12, is_INF_b_stage12;
   logic is_zero_a_stage12, is_zero_b_stage12;
   logic is_NAN_a_stage12, is_NAN_b_stage12;
   logic is_INF_a_stage13, is_INF_b_stage13;
   logic is_zero_a_stage13, is_zero_b_stage13;
   logic is_NAN_a_stage13, is_NAN_b_stage13;
   logic is_INF_a_stage14, is_INF_b_stage14;
   logic is_zero_a_stage14, is_zero_b_stage14;
   logic is_NAN_a_stage14, is_NAN_b_stage14;*/
   
   logic use_mul_buffer;
   assign bf16_ina = bf16_in_a[(C_sign_in+C_EXP_in+C_FRAC_MUL-1)-:C_sign_in + C_EXP_in + C_FRAC_in];
   assign bf16_inb = bf16_in_b[(C_sign_in+C_EXP_in+C_FRAC_MUL-1)-:C_sign_in + C_EXP_in + C_FRAC_in];
   assign     is_INF_a = (bf16_ina[C_FRAC_in+C_EXP_in-1:C_FRAC_in] == 8'hFF) && (bf16_ina[C_FRAC_in-1:0] == '0);
   assign     is_INF_b = (bf16_inb[C_FRAC_in+C_EXP_in-1:C_FRAC_in] == 8'hFF) && (bf16_inb[C_FRAC_in-1:0] == '0);
   assign     is_zero_b = (bf16_inb[C_FRAC_in+C_EXP_in-1:C_FRAC_in] == 8'h00) && (bf16_inb[C_FRAC_in-1:0] == '0);///1
   assign     is_NAN_b = (bf16_inb[C_FRAC_in+C_EXP_in-1:C_FRAC_in] == 8'hFF) && (bf16_inb[C_FRAC_in-1:0] != '0);///2
   //assign     Eo_buffer1_pre = (Eo_buffer=='d0)?8'd1:Eo_buffer - sub_one_buffer;
   assign     Eo_buffer1_pre = Eo_buffer - 1;
   always_ff@(posedge clk) begin
   begin
   bf16_in_a_P1 <= bf16_in_a;///1
   bf16_in_b_P1 <= bf16_in_b;
   carry_buffer <= carry;///1
   Frac_a_shift_buffer <= ({Frac_a});
   Frac_a_shift_buffer1 <= Frac_a_shift_buffer;
   Frac_a_shift_buffer2 <= Frac_a_shift_buffer1;
   sub_one_buffer <= sub_one;
   
   //Eo_buffer <= (Eo=='d0)? 8'd1:Eo - sub_one;
   Eo_buffer <= Eo;//(Eo=='d0)? 8'd1:Eo - sub_one;
   Eo_buffer1 <= Eo_buffer1_pre;//(Eo_buffer=='d0)?8'd1:Eo_buffer - sub_one_buffer;
   Eo_buffer2 <= Eo_buffer1;
   
  /* n_result <= n_result_pre;
   n_result_buffer <= n_result;
   n_result_buffer_1 <= n_result_buffer;
   n_result_buffer_2 <= n_result_buffer_1;
   n_result_buffer_3 <= n_result_buffer_2;
   n_result_buffer_4 <= n_result_buffer_3;
   n_result_buffer_5 <= n_result_buffer_4;
   n_result_buffer_6 <= n_result_buffer_5;
   n_result_buffer_7 <= n_result_buffer_6;
   n_result_buffer_8 <= n_result_buffer_7;
   n_result_buffer_9 <= n_result_buffer_8;
   n_result_buffer_10 <= n_result_buffer_9;*/
   result_sign_buffer1 <= result_sign;
   result_sign_buffer2 <= result_sign_buffer1;
   result_sign_buffer3 <= result_sign_buffer2;
   result_sign_buffer4 <= result_sign_buffer3;
   result_sign_buffer5 <= result_sign_buffer4;
   result_sign_buffer6 <= result_sign_buffer5;
   result_sign_buffer7 <= result_sign_buffer6;
   result_sign_buffer8 <= result_sign_buffer7;
   result_sign_buffer9 <= result_sign_buffer8;
   result_sign_buffer10 <= result_sign_buffer9;
   result_sign_buffer11 <= result_sign_buffer10;
   result_sign_buffer12 <= result_sign_buffer11;
   result_sign_buffer13 <= result_sign_buffer12;
   result_sign_buffer14 <= result_sign_buffer13;
   //result_sign_buffer15 <= (result_sign_buffer14||NAN_sign);
   is_INF_a_stage1 <= is_INF_a;
   is_INF_b_stage1 <= is_INF_b;
   is_zero_b_stage1 <= is_zero_b;
   //is_NAN_a_stage1 <= is_NAN_a;
   is_NAN_b_stage1 <= is_NAN_b;
   is_INF_a_stage2 <= is_INF_a_stage1;
   is_INF_b_stage2 <= is_INF_b_stage1;
   is_zero_b_stage2 <= is_zero_b_stage1;
   //is_NAN_a_stage2 <= is_NAN_a_stage1;
   is_NAN_b_stage2 <= is_NAN_b_stage1;
   is_INF_a_stage3 <= is_INF_a_stage2;   
   is_INF_b_stage3 <= is_INF_b_stage2;   
   is_zero_b_stage3 <= is_zero_b_stage2; 
   //is_NAN_a_stage3 <= is_NAN_a_stage2;   
   is_NAN_b_stage3 <= is_NAN_b_stage2;   
   is_INF_a_stage4 <= is_INF_a_stage3;   
   is_INF_b_stage4 <= is_INF_b_stage3;   
   is_zero_b_stage4 <= is_zero_b_stage3; 
   //is_NAN_a_stage4 <= is_NAN_a_stage3;   
   is_NAN_b_stage4 <= is_NAN_b_stage3; 
   is_INF_a_stage5 <= is_INF_a_stage4;   
   is_INF_b_stage5 <= is_INF_b_stage4;   
   is_zero_b_stage5 <= is_zero_b_stage4; 
   //is_NAN_a_stage5 <= is_NAN_a_stage4;   
   is_NAN_b_stage5 <= is_NAN_b_stage4; 
   is_INF_a_stage6 <= is_INF_a_stage5;   
   is_INF_b_stage6 <= is_INF_b_stage5;   
   is_zero_b_stage6 <= is_zero_b_stage5; 
   //is_NAN_a_stage6 <= is_NAN_a_stage5;   
   is_NAN_b_stage6 <= is_NAN_b_stage5; 
   is_INF_a_stage7 <= is_INF_a_stage6;   
   is_INF_b_stage7 <= is_INF_b_stage6;   
   is_zero_b_stage7 <= is_zero_b_stage6; 
   //is_NAN_a_stage7 <= is_NAN_a_stage6;   
   is_NAN_b_stage7 <= is_NAN_b_stage6; 
   is_INF_a_stage8 <= is_INF_a_stage7;   
   is_INF_b_stage8 <= is_INF_b_stage7;   
   is_zero_b_stage8 <= is_zero_b_stage7; 
   //is_NAN_a_stage8 <= is_NAN_a_stage7;   
   is_NAN_b_stage8 <= is_NAN_b_stage7; 
   is_INF_a_stage9 <= is_INF_a_stage8;   
   is_INF_b_stage9 <= is_INF_b_stage8;   
   is_zero_b_stage9 <= is_zero_b_stage8; 
   //is_NAN_a_stage9 <= is_NAN_a_stage8;   
   is_NAN_b_stage9 <= is_NAN_b_stage8; 
   is_INF_a_stage10 <= is_INF_a_stage9;   
   is_INF_b_stage10 <= is_INF_b_stage9;   
   is_zero_b_stage10 <= is_zero_b_stage9; 
   //is_NAN_a_stage10 <= is_NAN_a_stage9;   
   is_NAN_b_stage10 <= is_NAN_b_stage9; 

   
   mul_result_buffer <= mul_result;///10
   lookup_table_frac_buffer <= lookup_table_frac;
   Frac_b_shift_buffer <= Frac_b_shift;
   end end

   always_ff@(posedge clk) begin
   bf16_in_a_buffer <= bf16_ina;
   bf16_in_a_buffer1 <= bf16_in_a_buffer;
   bf16_in_a_buffer2 <= bf16_in_a_buffer1;
   bf16_in_b_buffer <= bf16_inb;
   bf16_in_b_buffer1 <= bf16_in_b_buffer;
   bf16_in_b_buffer2 <= bf16_in_b_buffer1;
   end
   
   assign result_sign = bf16_ina[C_FRAC_in+C_EXP_in]^bf16_inb[C_FRAC_in+C_EXP_in];
   assign E_a = bf16_ina[C_FRAC_in+C_EXP_in-1:C_FRAC_in];
   assign E_b = bf16_inb[C_FRAC_in+C_EXP_in-1:C_FRAC_in];
   assign Frac_a = bf16_ina[C_FRAC_in-1:0];
   assign Frac_b = bf16_inb[C_FRAC_in-1:0];
  // assign a_not_normal = (E_a == 8'd0);//&&(|Frac_a);   
   //assign Frac_a_shift = {Frac_a}<<cnt_o_a;
   assign Frac_b_shift = Frac_b;//{Frac_b}<<cnt_o_b;
   assign carry = ~(|Frac_b_shift);
   assign sub_one = (|Eo[7:1]); ///if(Eo >1)
   //assign b_1 = (E_b==8'd254);
   //assign b_2 = (E_b==8'd0);
   
   assign mul_in_a = use_mul_buffer?{bf16_in_a_P1}:///1
   {bf16_in_a_buffer2[C_sign_in + C_EXP_in + C_FRAC_in -1],
   bf16_in_a_buffer2[C_EXP_in + C_FRAC_in -1:C_FRAC_in],///3
   Frac_a_shift_buffer2,{(C_FRAC_MUL-C_FRAC_in){1'd0}}};
   
   assign mul_in_b = use_mul_buffer?{bf16_in_b_P1}:
   {bf16_in_b_buffer2[C_sign_in + C_EXP_in + C_FRAC_in -1],
   Eo_buffer2,
   lookup_table_frac_buffer};
   
   assign result_exp = mul_result_buffer[(C_EXP_in+C_FRAC_MUL-1)-:8];
   //assign final_exp = result_exp - cnt_o_a_buffer10 - n_result_buffer_7;//+ cnt_o_b_buffer10 - n_result_buffer_7;//jia yiceng liushuixian /////////8
   //assign final_exp = result_exp ;//- n_result_buffer_10;
   //assign right_carry_buffer = ~final_exp_buffer + 1'b1;
   /*
   RAM_div#(
   .data_width(C_FRAC_MUL),   
   .addr_width(C_FRAC_in)     
   )RAM_div(
  .clk(clk),                      
  .addr(Frac_b_shift_buffer),    
  .dout(lookup_table_frac)      
   );*/
assign Eo_ppp = 8'd254 - E_b + carry;

always_comb begin
/*case({b_2,b_1})///b_2 :x_feigui     b_1: E == 254
2'b01:Eo = '0;
2'b10:Eo = 8'd253 + carry;//not add cnt_o_b
default :Eo = 8'd254 - E_b + carry; 
endcase*/
//if(b_1) begin
//Eo = '0;
//end else 
begin
Eo = Eo_ppp;//8'd254 - E_b + carry; 
end
end

//always_comb begin
//n_result_pre = 'd0;
//if(Eo_buffer == 'd0) begin
//n_result_pre = 2'd2 - carry_buffer;
//end else if(Eo_buffer == 'd1) begin
//n_result_pre = 2'd1;
//end end
/*
 fpu_multiplier#(
  .C_SIGN(1),
  .C_EXP(8),
  .C_MANT(C_FRAC_MUL)
  )fpu_exp8_frac16(
  .clk(clk),
  .a(mul_in_a),
  .b(mul_in_b),
  .result(mul_result)
  );  */
fpu_mul#(
  .C_SIGN(1),
  .C_EXP(8),
  .C_MANT(C_FRAC_MUL)
  ) fpu_mul(
  .clk(clk),
  .a(mul_in_a),
  .b(mul_in_b),
  .result(mul_result)///9
    );
  
  always_ff@(posedge clk) begin
  //final_exp_buffer <= final_exp;
  result_exp_buffer <= result_exp;
  mul_result_buffer1 <= mul_result_buffer;
  //right_carry_buffer <= right_carry;
  end
 always_comb begin
 //out_frac_pre = 0;
// out_exp_pre = 0;
// is_overflow = ((final_exp_buffer[8:7]==2'b10) || (final_exp_buffer[8:0] == 9'b011111111));
// if(~final_exp_buffer[8] && |(final_exp_buffer[7:0])) begin
 out_exp_pre = /*final_exp_buffer*/result_exp[7:0];
 out_frac_pre = {/*mul_result_buffer1*/mul_result_buffer[C_FRAC_MUL-1:0]/*,10'd0*/};
 //end //else if((final_exp_buffer[8:7]==2'b11 || final_exp_buffer == 8'd0) && result_exp_buffer==8'd0) begin
// out_frac_pre = {mul_result_buffer1[13:0],10'd0}>>(right_carry_buffer);
 //end else if((final_exp_buffer[8:7]==2'b11 || final_exp_buffer == 8'd0) && |(result_exp_buffer))begin
 //out_frac_pre = {1'b1,mul_result_buffer1[13:0],9'd0}>>(right_carry_buffer);
 //end 
 end
 
 always_ff@(posedge clk)
begin 
out_frac_buffer <= out_frac_pre;
out_exp_buffer <= out_exp_pre; ///11
end
 Normaling_div #(
.C_FRAC_MUL(C_FRAC_MUL),
.C_sign_out(C_sign_out),
.C_EXP_out(C_EXP_out),//Don't change it
.C_FRAC_out(C_FRAC_out)
)Normaling_div(
 .clk(clk),
 .is_INF_a(is_INF_a_stage10),
 .is_INF_b(is_INF_b_stage10),   
 .is_NAN_a(is_NAN_a_stage10),
 .is_NAN_b(is_NAN_b_stage10),   
 .NAN_sign(NAN_sign),
 .is_zero_a(0),
 .is_zero_b(is_zero_b_stage10), 
.exp_pre(out_exp_buffer),
.frac_pre(out_frac_buffer),
.exp_out(out_exp),
.frac_out(out_frac)
 );
 always_ff@(posedge clk) begin
 use_mul_buffer <= mul_use;
 //use_mul_buffer1 <= use_mul_buffer;
 end
 assign bf16_out = {result_sign_buffer11,out_exp,out_frac};
 assign mul_result_out = mul_result;
endmodule
