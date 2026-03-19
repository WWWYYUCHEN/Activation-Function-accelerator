`timescale 1ns/1ps
module e_to_the_power_of_f_decimal #(
parameter look_up_table_width = 11, 
parameter C_SIGN = 1, 
parameter C_EXP = 8,
parameter bf16_MANT = 11
)(
input logic  clk,
input logic  [C_SIGN+C_EXP+look_up_table_width:0] decimal_part,
//output logic sub_lookup_table,
output logic sub_able,
output logic [bf16_MANT-1:0] mantissa_out
 );
 logic [bf16_MANT-1:0] mantissa_out_look_up_table;
 logic [look_up_table_width-1:0] addr_in;   
 assign mantissa_out = mantissa_out_look_up_table;
 
 always@(posedge clk) begin
 //sub_lookup_table <= (addr_in==2047);//addr_in[look_up_table_width-1] && ~|(mantissa_out_look_up_table);
 sub_able <= |(addr_in);
 end
 
 decimal_to_addr decimal_to_addr(
 .clk(clk),
 .decimal_part(decimal_part),
 .addr_in(addr_in)
 ); 
ram_e_to_the_power_of_decimal#(
.data_width(bf16_MANT),
.addr_width(look_up_table_width)
)ram_e_to_the_power_of_decimal(
 .clk(clk),
 .addr(addr_in), 
 .dout(mantissa_out_look_up_table)
);    
endmodule
