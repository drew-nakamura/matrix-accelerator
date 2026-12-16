`timescale 1ns / 1ps

// clock_divider #(
//         .N(2)
//     ) clk_div_inst (
//         .clk_in(CLK),
//         .reset(BTNC),
//         .divided_clk(clk_50)
//     );

module clock_divider #(
    parameter int N = 2
)(
    input  logic clk_in,
    input  logic reset,
    output logic divided_clk
);

    logic [N-1:0] count = '0;

    always_ff @(posedge clk_in or posedge reset) begin
        if (reset) begin
            count <= 0;
        end else begin
            count <= count + 1;
        end
    end
    assign divided_clk = count[N-1];

endmodule