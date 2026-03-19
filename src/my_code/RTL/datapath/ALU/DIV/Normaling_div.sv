`timescale 1ns/1ps
module Normaling_div#(
C_FRAC_MUL = 14,
C_sign_out = 1,
C_EXP_out = 8,//Don't change it
C_FRAC_out = 7
)(
input logic clk,
input logic is_INF_a,is_INF_b,
input logic is_NAN_a,is_NAN_b,
input logic is_zero_a,is_zero_b,
input logic [C_EXP_out-1:0] exp_pre,
input logic [C_FRAC_MUL-1:0]  frac_pre,
output logic NAN_sign,
output logic [C_EXP_out-1:0]exp_out,
output logic [C_FRAC_out-1:0] frac_out
    );
    logic [C_EXP_out-1:0]exp_out_special,exp_out_special_buffer;    
    logic [C_FRAC_out-1:0] frac_out_special,frac_out_special_buffer;  
    logic [C_FRAC_out-1:0] frac_cal; 
    logic [C_EXP_out-1:0] exp_cal;
    logic add,carry;
    logic special,special_buffer;
    assign carry = (&frac_pre[(C_FRAC_MUL-1)-:8]);   
    assign add = ((frac_pre[(C_FRAC_MUL-1)-6])||(|frac_pre[(C_FRAC_MUL-1)-8:0]))&&frac_pre[(C_FRAC_MUL-1)-7];
    assign frac_cal = frac_pre[(C_FRAC_MUL-1)-:7] + add;   
    assign exp_cal = exp_pre + carry;
    
    always_comb begin
    NAN_sign = 0;
    special = '0;
    exp_out_special = 8'd0;                                    
    frac_out_special = '0;
    if ((is_NAN_b || is_zero_b) ||(is_INF_a & is_INF_b)) begin
    special = 1;
    NAN_sign = 1;
    exp_out_special = 8'b11111111;
    frac_out_special ={{(C_FRAC_out){1'b1}}}; //{1'b1,{(C_FRAC_out-1){1'b0}}};//7'b1000000;
    end
    /*else if (is_INF_a & is_INF_b) begin
    NAN_sign = 1;
    special = 1;
    exp_out_special = 8'b11111111;
    frac_out_special = {{(C_FRAC_out){1'b1}}};
    end*/
    
    //else if (is_zero_a || is_INF_b) begin
   // special = 1;
   // exp_out_special = 8'b00000000;
   // frac_out_special =  {{(C_FRAC_out){1'b0}}};    
   // end
   
   
   // else if(is_INF_a)begin
   // special = 1;
   // exp_out_special = 8'b11111111;
   // frac_out_special =  {{(C_FRAC_out){1'b0}}};    
    end //end
    
    always_ff@(posedge clk) begin
    special_buffer <= special;
    exp_out_special_buffer <= exp_out_special;
    frac_out_special_buffer <= frac_out_special;
    end
    
    always_comb begin
    if(special_buffer) begin
    exp_out = exp_out_special_buffer;    
    frac_out = frac_out_special_buffer;  
    end //else if(is_overflow) begin
   // exp_out = 8'b11111111;
   // frac_out = {{(C_FRAC_out){1'b0}}};     
  //  end 
    else begin
    exp_out = exp_cal;       //11      
    frac_out = frac_cal;             
    end end
endmodule
