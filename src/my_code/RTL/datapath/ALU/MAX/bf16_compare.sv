`timescale 1ns/1ps
module bf16_compare (
    input  logic [15:0] a,
    input  logic [15:0] b,
    output logic [15:0] max_out  // 输出较大值，优先传播NaN
);

    // 解析字段
    wire        sign_a = a[15];
    wire        sign_b = b[15];
    wire [7:0]  exp_a  = a[14:7];
    wire [7:0]  exp_b  = b[14:7];
    wire [6:0]  frac_a = a[6:0];
    wire [6:0]  frac_b = b[6:0];
    wire compare;
  //  wire        a_is_nan = (exp_a == 8'hFF) && (frac_a != 7'h00);
  //  wire        b_is_nan = (exp_b == 8'hFF) && (frac_b != 7'h00);
    wire NAN;
    wire [15:0] mag_a  = {1'b0, a[14:0]};
    wire [15:0] mag_b  = {1'b0, b[14:0]};
    wire        b_larger_normal;
    assign compare = (mag_b > mag_a);
    assign b_larger_normal = (sign_a != sign_b) ? (sign_a == 1'b1) :
                             (sign_a == 1'b0)   ? compare  :  (~compare);
   // assign NAN = a_is_nan||b_is_nan;
    always_comb begin
        begin
            max_out = b_larger_normal ? b : a;  // 正常比较
        end
    end

endmodule