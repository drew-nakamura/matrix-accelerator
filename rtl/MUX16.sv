`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/04/2026 10:23:23 AM
// Design Name: 
// Module Name: MUX16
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


module MUX16(
    input logic [31:0] A, B, C, D, E, F, G, H, I, J, K, L, M, N, O, P,
    input logic [3:0] SEL1, SEL2,
    output logic [31:0] OUT1, OUT2
    );
    
    always_comb begin
        case(SEL1)
            4'd0: OUT1 = A;
            4'd1: OUT1 = B;
            4'd2: OUT1 = C;
            4'd3: OUT1 = D;
            4'd4: OUT1 = E;
            4'd5: OUT1 = F;
            4'd6: OUT1 = G;
            4'd7: OUT1 = H;
            4'd8: OUT1 = I;
            4'd9: OUT1 = J;
            4'd10: OUT1 = K;
            4'd11: OUT1 = L;
            4'd12: OUT1 = M;
            4'd13: OUT1 = N;
            4'd14: OUT1 = O;
            4'd15: OUT1 = P;
        endcase
        case(SEL2)
            4'd0: OUT2 = A;
            4'd1: OUT2 = B;
            4'd2: OUT2 = C;
            4'd3: OUT2 = D;
            4'd4: OUT2 = E;
            4'd5: OUT2 = F;
            4'd6: OUT2 = G;
            4'd7: OUT2 = H;
            4'd8: OUT2 = I;
            4'd9: OUT2 = J;
            4'd10: OUT2 = K;
            4'd11: OUT2 = L;
            4'd12: OUT2 = M;
            4'd13: OUT2 = N;
            4'd14: OUT2 = O;
            4'd15: OUT2 = P;
        endcase
    end
    
endmodule