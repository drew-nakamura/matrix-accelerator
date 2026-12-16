`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/05/2026 12:11:02 PM
// Design Name: 
// Module Name: SystolicMAC
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module SystolicMAC(
    input logic CLK, 
    input logic RST,
    input logic [7:0] opx,
    input logic [7:0] opy, 
    output logic [31:0] out
    );
    
    logic [31:0] acc;
    always_ff@(posedge CLK) begin
        if(RST) begin
            out = 32'b0;
            acc = 32'b0;
        end else begin
            out = 32'($signed(opx) * $signed(opy)) + acc;
            acc = out;
        end
    end

endmodule