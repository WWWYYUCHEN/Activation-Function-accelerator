`timescale 1ns/1ps
//(*use_dsp = "yes"*)
module fpu_mantissa_calculator#(
parameter C_SIGN = 1, 
parameter C_EXP = 8,
parameter C_MANT = 14
)( 
    input logic clk,
    input logic [C_MANT:0] mantissa_a, mantissa_b,
   //(* use_dsp48 = "yes" *)
    output logic [C_MANT-1:0] mantissa_result,///7
    input  logic  [2*C_MANT+1+C_EXP:0] mantissa_product,///7
    output logic [2*C_MANT+1:0] mantissa_product_no_buffer,
    output logic [$clog2(C_MANT+2)-1:0] mantissa_shift_right_able,
    
    output logic normalizing_shift_next,
    output logic normalizing_shift///3
);  

    logic [C_MANT:0] mantissa_a_buffer,mantissa_b_buffer;
    (* use_dsp48 = "yes" *)
    logic [2*C_MANT+1:0] mantissa_product_no_pre;
    logic [2*C_MANT+1:0] mantissa_product_no,mantissa_product_no_buffer1,mantissa_product_no_buffer2,
    mantissa_product_no_buffer3,mantissa_product_no_buffer4;
    logic [2*C_MANT+1+C_EXP:0] mantissa_product_shift;
    logic [$clog2(C_MANT+1)-1:0]cnt_o;
    logic [$clog2(C_MANT+2)-1:0] C_MANT_AND_1;
    logic mantissa_add_en,mantissa_add_en_normalizing;
    
    assign C_MANT_AND_1 = C_MANT+1;
  //  (*use_dsp = "no"*)
    assign mantissa_product_no_pre = mantissa_a_buffer * mantissa_b_buffer;
    always_ff@(posedge clk) begin
    mantissa_product_no <= mantissa_product_no_pre; ///2
    mantissa_product_no_buffer <= mantissa_product_no;   ///3
    mantissa_product_no_buffer1 <= mantissa_product_no_buffer;///4
    mantissa_product_no_buffer2 <= mantissa_product_no_buffer1;///5
    mantissa_product_no_buffer3 <= mantissa_product_no_buffer2;///6
    mantissa_product_no_buffer4 <= mantissa_product_no_buffer3;///7
    mantissa_a_buffer <= mantissa_a;///1
    mantissa_b_buffer <= mantissa_b;///1
    end 
    
   // (*use_dsp = "no"*)
    always_comb begin
    if(mantissa_product_no_buffer4[2*C_MANT+1]) mantissa_product_shift = mantissa_product>>1;
    else mantissa_product_shift = mantissa_product;///7
    end
    
    //assign mantissa_product_shift = mantissa_product>>(mantissa_product_no[2*C_MANT+1]);
    
    assign mantissa_add_en = mantissa_product_shift[C_MANT+C_EXP-1]&&((|mantissa_product_shift[C_MANT+C_EXP-2:0])||mantissa_product_shift[C_MANT+C_EXP]);//mantissa_product[14]&&((|mantissa_product[13:0])||mantissa_product[15]);    
   // assign mantissa_add_en_normalizing =mantissa_product[C_EXP+C_MANT]&&((|mantissa_product[C_MANT+C_EXP-1:0])||mantissa_product[C_MANT+C_EXP+1]);// mantissa_product[15]&&((|mantissa_product[14:0])||mantissa_product[16]);
    ////7
    assign normalizing_shift_next =~mantissa_product_no_buffer4[2*C_MANT+1] && mantissa_product[(2*C_MANT+1+C_EXP-2)-:(C_MANT+1)]=={(C_MANT+1){1'b1}};//8'b11111111 ; //~mantissa_product_no[15] && mantissa_product[21:14]==8'b11111111 ;
    
    assign normalizing_shift = mantissa_product_no_buffer[2*C_MANT+1]; ///3
    
    assign mantissa_shift_right_able = C_MANT_AND_1 - cnt_o;///3
   // (* use_dsp48 = "yes" *)
    assign mantissa_result = mantissa_product_shift[(2*C_MANT+1+C_EXP-2)-:C_MANT] + mantissa_add_en;///7
    lzc #(
  .WIDTH(C_MANT+1),
  .MODE(1),
  .CNT_WIDTH($clog2(C_MANT+1))
) lzc (
  .in_i({|(mantissa_product_no_buffer[(2*C_MANT+1)-:2]),mantissa_product_no_buffer[(2*C_MANT-1)-:C_MANT]}),
  .cnt_o(cnt_o)
);

endmodule   