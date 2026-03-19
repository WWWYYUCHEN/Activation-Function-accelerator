`timescale 1ns/1ps
module bf_to_int_frac_splitter #(
parameter C_SIGN = 1, 
parameter C_EXP = 8,
parameter lookuptable_width = 11,
parameter C_MANT = 18
)(
    input  logic [C_SIGN+C_EXP+C_MANT-1:0] bf_in,
    output logic special,
    output logic is_NAN,
    output logic is_INF,
    output logic [15:0] integer_part,
    output logic [C_SIGN+C_EXP+lookuptable_width:0] decimal_part
);

    logic sign ;//= bf16_in[15];
    logic [C_EXP-1:0] E ;//= bf16_in[14:7];
    logic [C_MANT-1:0] F ;//= bf16_in[6:0];
    logic [C_SIGN+C_EXP+lookuptable_width:0]decimal_part_out;
    logic [15:0]integer_part_out;
    assign sign = bf_in[C_SIGN+C_EXP+C_MANT-1];
    assign E = bf_in[C_EXP+C_MANT-1:C_MANT];
    assign F = bf_in[C_MANT-1:0];
    assign is_NAN = (E==8'b11111111)&&(|F);
    assign is_INF = (E==8'b11111111)&&(~(|F));
     
    
    special_bf_to_int_frac_case_handler #(
    .C_SIGN(C_SIGN),  
    .C_EXP(C_EXP),   
    .C_MANT(C_MANT)  
  )special_bf_to_int_frac_case_handler(
    .sign(sign),
    .E(E),
    .is_NAN(is_NAN),
    .is_INF(is_INF),
    .special(special)
    );
    
    INT_splitter  #(
    .C_SIGN(C_SIGN),  
    .C_EXP(C_EXP),   
    .C_MANT(C_MANT)  
  ) INT_splitter(
    .sign(sign),
    .special(special),
    .E(E),
    .F(F),
    .integer_part(integer_part_out)
    );

    DEC_splitter#(
    .C_SIGN(C_SIGN),  
    .C_EXP(C_EXP),   
    .lookuptable_width(11),
    .C_MANT(C_MANT)  
  ) DEC_splitter(
    .special(special),
    .sign(sign),
    .E(E),
    .F(F),
    .decimal_part(decimal_part_out)
    );
    
    assign integer_part = integer_part_out;
    assign decimal_part = decimal_part_out;
    
    
endmodule