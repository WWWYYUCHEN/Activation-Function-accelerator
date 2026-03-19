`timescale 1ns/1ps
module bf16_max_dual #(
    parameter DATA_NUM = 384           // 总数据量（偶数）
)(
    input  logic        clk,
    input  logic        rst,
    input  logic        valid_in,     // 输入有效
    input  logic [15:0] data_a,       // 第一个输入
    input  logic [15:0] data_b,       // 第二个输入
    output logic        valid_out,    // 输出有效
    output logic [15:0] max_out       // 最大值输出
);

    logic [15:0] current_max;         // 当前最大值
    logic [15:0] pair_max;            // 输入对中的较大值
    logic [15:0] next_max;            // 下一轮最大值
    logic [$clog2(DATA_NUM)-1:0] cnt; // 计数器
    logic running;
    bf16_compare u_cmp_pair (
        .a(data_a),
        .b(data_b),
        .max_out(pair_max)
    );
    bf16_compare u_cmp_max (
        .a(current_max),
        .b(pair_max),
        .max_out(next_max)
    );
    always_ff @(posedge clk) begin
        if (rst) begin
            current_max <= 16'h0000;   
            cnt <= '0;
            running <= 1'b0;
            valid_out <= 1'b0;
        end else begin
            if (valid_in && !running) begin
                current_max <= pair_max;
                cnt <= 1;
                running <= 1'b1;
                valid_out <= 1'b0;
            end else if (valid_in && running) begin
                current_max <= next_max;
                cnt <= cnt + 1;
                if (cnt == DATA_NUM - 1) begin
                    valid_out <= 1'b1;
                    running <= 1'b0;
                    cnt <= 0;
                end
            end
        end
    end
    assign max_out = current_max;

endmodule