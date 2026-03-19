`timescale 1ns/1ps
module special_case_handler_adder #(
C_sign = 1,
C_EXP = 8,
C_FRAC = 7
)(  
    input logic clk,
    input a_sign,
    input b_sign,
    input a_inf,
    input b_inf,
    input a_nan,
    input b_nan,
    input larger_sign,
    input shift,
    input logic [C_EXP-1:0] normalized_exp,
    input logic [C_FRAC:0] normalized_mantissa,
    output logic [C_sign + C_EXP + C_FRAC - 1:0] high_precision_out
); 

    logic a_inf_buffer;
    logic b_inf_buffer;
    logic a_nan_buffer;
    logic b_nan_buffer;
    logic invalid;
    logic larger_sign_buffer,larger_sign_buffer1,shift_buffer,invalid_buffer,invalid_buffer1,invalid_buffer2,invalid_buffer3,invalid_buffer4;//,invalid_buffer5,invalid_buffer6;
   // always_ff@() begin
    logic [C_EXP-1:0] normalized_exp_buffer;
    logic [C_FRAC:0] normalized_mantissa_buffer;
    logic spe,a_inf_buffer1,b_inf_buffer1,a_sign_buffer,b_sign_buffer,a_sign_buffer1,b_sign_buffer1;
    //end
    assign invalid = a_nan_buffer || b_nan_buffer || a_inf_buffer || b_inf_buffer;
    logic [C_sign + C_EXP + C_FRAC - 1:0] high_precision_out_special,high_precision_out_special_buffer,
    high_precision_out_special_buffer1,high_precision_out_special_buffer2,high_precision_out_special_buffer3;//,high_precision_out_special_buffer4;
    always_ff@(posedge clk) begin
    a_inf_buffer <= a_inf;
    b_inf_buffer <= b_inf;
    a_sign_buffer <= a_sign;
    b_sign_buffer <= b_sign;
    a_sign_buffer1 <= a_sign_buffer;
    b_sign_buffer1 <= b_sign_buffer;
    a_inf_buffer1 <= a_inf_buffer;
    b_inf_buffer1 <= b_inf_buffer;
    normalized_exp_buffer <= normalized_exp;
    normalized_mantissa_buffer <= normalized_mantissa;
    larger_sign_buffer <= larger_sign;
    larger_sign_buffer1 <= larger_sign_buffer;
    shift_buffer <= shift;
    invalid_buffer <= invalid;
    invalid_buffer1 <= invalid_buffer;
    invalid_buffer2 <= invalid_buffer1;
    invalid_buffer3 <= invalid_buffer2;
    invalid_buffer4 <= invalid_buffer3;
    //invalid_buffer5 <= invalid_buffer4;
    //invalid_buffer6 <= invalid_buffer5;
    //high_precision_out_special_buffer <= high_precision_out_special;
    high_precision_out_special_buffer1 <= high_precision_out_special_buffer;
    high_precision_out_special_buffer2 <= high_precision_out_special_buffer1;
    high_precision_out_special_buffer3 <= high_precision_out_special_buffer2;
   // high_precision_out_special_buffer4 <= high_precision_out_special_buffer3;
    a_inf_buffer <= a_inf;
    b_inf_buffer <= b_inf;
    a_nan_buffer <= a_nan;
    b_nan_buffer <= b_nan;
    
    
    
    
        if (a_nan_buffer || b_nan_buffer) begin
               spe <= 1;
               high_precision_out_special <= {16'hFFFF,{(C_FRAC-7){1'b0}}};
          end else if (a_inf_buffer && b_inf_buffer) begin
            if (a_sign_buffer == b_sign_buffer) begin
                spe <= 1;
                high_precision_out_special <= {{a_sign_buffer, 8'hFF, 7'b0},{(C_FRAC-7){1'b0}}};
            end else begin
                spe <= 1;
                high_precision_out_special <= {16'hFFFF,{(C_FRAC-7){1'b0}}};
            end end else begin
            spe <= 0;
            end
        
        if(spe) begin 
            high_precision_out_special_buffer <= high_precision_out_special;
        end else if (a_inf_buffer1) begin
            high_precision_out_special_buffer <= {{a_sign_buffer1, 8'hFF, 7'b0},{(C_FRAC-7){1'b0}}};
        end else if (b_inf_buffer1) begin
            high_precision_out_special_buffer <= {{b_sign_buffer1, 8'hFF, 7'b0},{(C_FRAC-7){1'b0}}};
        end end

        always_comb begin
        if(invalid_buffer4) begin
        high_precision_out = high_precision_out_special_buffer3;
        end else if ((normalized_mantissa_buffer == '0)&&(~shift_buffer)) begin
            high_precision_out = 'd0;
        end else if (normalized_exp_buffer == 8'b11111111 ) begin
            high_precision_out =  {larger_sign_buffer1, normalized_exp_buffer, {C_FRAC{1'd0}}};
        end else begin
            high_precision_out =  {larger_sign_buffer1, normalized_exp_buffer,normalized_mantissa_buffer[C_FRAC-1:0]};
        end end
endmodule