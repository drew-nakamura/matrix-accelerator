`timescale 1ns / 1ps

module MCU_WRAPPER_simple_tb;

    logic        CLK = 0;
    logic        BTNC = 1;          // reset held from time 0
    logic [3:0]  BTNS = 0;
    logic [15:0] SWITCHES = 0;
    logic [15:0] LEDS;
    logic [7:0]  CATHODES;
    logic [3:0]  ANODES;

    MCU_WRAPPER dut (.*);

    always #5 CLK = ~CLK;           // 100 MHz;

    initial begin
        repeat (10) @(posedge CLK); // hold reset
        @(negedge CLK);
        BTNC = 0;

        repeat (8000) @(posedge CLK);   // plenty for the matmul program
        $finish;
    end

endmodule