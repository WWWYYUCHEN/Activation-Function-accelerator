`timescale 1ns/1ps
module decimal_to_addr#(
parameter C_SIGN = 1, 
parameter C_EXP = 8,
parameter C_MANT = 18,
parameter look_up_table_width = 11
)(
input logic clk,
input logic [C_SIGN+C_EXP+look_up_table_width:0] decimal_part,
output logic [look_up_table_width-1:0] addr_in
    );
//logic [look_up_table_width-1:0] addr_in_pre;    
logic sign,sign_buffer,sign_buffer1;
logic [C_EXP-1:0] exp,exp_buffer,exp_buffer1;
//(*use_dsp = "yes"*)
logic [look_up_table_width:0] frac,frac_shift,frac_shift_buffer,frac_Negative,frac_Positive,frac_Negative_buffer,frac_Positive_buffer;    
logic [3:0] shift;
logic add_one,add_one_buffer;
logic can,can_buffer;
//logic shift_no;
assign  sign = decimal_part[C_SIGN+C_EXP+look_up_table_width];
assign  exp = decimal_part[(look_up_table_width+C_EXP)-:C_EXP];   
assign  frac = {decimal_part[(look_up_table_width)-:(look_up_table_width+1)]};   
assign  shift = 126-exp;
assign  frac_shift = frac >>shift;
assign  add_one = frac_shift_buffer[0] && (frac_shift_buffer[look_up_table_width:1] != {look_up_table_width{1'b1}}) ;

assign  frac_Positive = (frac_shift_buffer+add_one);
assign  frac_Negative = ~(frac_shift_buffer) + 2'b10;
assign  can = exp_buffer>117 && exp_buffer<=126;
//assign  frac_final = sign?frac_Negative[(look_up_table_width)-:look_up_table_width]:frac_Positive[(look_up_table_width)-:look_up_table_width];
always_comb begin   
//shift_no = 0; 
/*if(exp_buffer>117 && exp_buffer<=126) begin
   addr_in_pre = sign_buffer?frac_Negative[(look_up_table_width)-:look_up_table_width]:frac_Positive[(look_up_table_width)-:look_up_table_width];
end else begin
   //shift_no = 1;
   addr_in_pre = '0;
end */
if(can_buffer/*exp_buffer1>117 && exp_buffer1<=126*/) begin
   addr_in = sign_buffer1?frac_Negative_buffer[(look_up_table_width)-:look_up_table_width]:frac_Positive_buffer[(look_up_table_width)-:look_up_table_width];
end else begin
   //shift_no = 1;
   addr_in = '0;
end

end   
always_ff@(posedge clk) begin
//addr_in <= addr_in_pre;
can_buffer <= can;
exp_buffer <= exp;
exp_buffer1 <= exp_buffer;
sign_buffer <= sign;
sign_buffer1 <= sign_buffer;
frac_shift_buffer <= frac_shift;
add_one_buffer <= add_one;
frac_Negative_buffer <= frac_Negative;
frac_Positive_buffer <= frac_Positive;
end
endmodule
