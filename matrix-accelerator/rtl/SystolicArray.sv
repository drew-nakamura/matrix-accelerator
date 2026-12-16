`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/05/2026 05:36:41 PM
// Design Name: 
// Module Name: SystolicArray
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

// SystolicArray (
//     .CLK(),
//     .RST(),
//     .en(),
//     .A(),
//     .b(),
//     .PE_SEL1(),
//     .PE_SEL2(),
//     .R1(),
//     .R2(),
//     .done()
// );

module SystolicArray(
    input logic CLK, 
    input logic RST, 
    input logic en,
    input logic [31:0] A,
    input logic [31:0] B,
    input logic [3:0] PE_SEL1, PE_SEL2,
    output logic [31:0] R1, R2,
    output logic done
    );
    
    logic prev_en;
    logic [4:0] cycle;
    logic MAC_RST;
    logic [7:0] MX [15:0];
    logic [7:0] MY [15:0];
    logic [31:0] MOUT [15:0]; 
    logic [31:0] A0, A1, A2, A3, B0, B1, B2, B3;
    
    always_ff @(posedge CLK) begin
        if(RST) begin
            cycle <= 0;
            done <= 0;
        end 
        else if(en) begin
            if(cycle == 4'd11) begin
                done <= 1;
            end 
            else if(cycle < 11) cycle <= cycle + 1'b1;
        end
        else begin
            cycle <= 0;
            done <= 0;
        end
        prev_en = en;
    end
    
    SystolicMAC PE1(
        .CLK(CLK), 
        .RST(RST || MAC_RST), 
        .opx(MX[0]), 
        .opy(MY[0]), 
        .out(MOUT[0])
    );
    
    SystolicMAC PE2(
        .CLK(CLK), 
        .RST(RST || MAC_RST), 
        .opx(MX[1]), 
        .opy(MY[1]), 
        .out(MOUT[1])
    );
    
    SystolicMAC PE3(
        .CLK(CLK), 
        .RST(RST || MAC_RST), 
        .opx(MX[2]), 
        .opy(MY[2]), 
        .out(MOUT[2])
    );
    
    SystolicMAC PE4(
        .CLK(CLK), 
        .RST(RST || MAC_RST), 
        .opx(MX[3]), 
        .opy(MY[3]), 
        .out(MOUT[3])
    );
    
    SystolicMAC PE5(
        .CLK(CLK), 
        .RST(RST || MAC_RST), 
        .opx(MX[4]), 
        .opy(MY[4]), 
        .out(MOUT[4])
    );
    
    SystolicMAC PE6(
        .CLK(CLK), 
        .RST(RST || MAC_RST), 
        .opx(MX[5]), 
        .opy(MY[5]), 
        .out(MOUT[5])
    );
    
    SystolicMAC PE7(
        .CLK(CLK), 
        .RST(RST || MAC_RST), 
        .opx(MX[6]), 
        .opy(MY[6]), 
        .out(MOUT[6])
    );
    
    SystolicMAC PE8(
        .CLK(CLK), 
        .RST(RST || MAC_RST), 
        .opx(MX[7]), 
        .opy(MY[7]), 
        .out(MOUT[7])
    );
    
    SystolicMAC PE9(
        .CLK(CLK), 
        .RST(RST || MAC_RST), 
        .opx(MX[8]), 
        .opy(MY[8]), 
        .out(MOUT[8])
    );
    
    SystolicMAC PE10(
        .CLK(CLK), 
        .RST(RST || MAC_RST), 
        .opx(MX[9]), 
        .opy(MY[9]), 
        .out(MOUT[9])
    );
    
    SystolicMAC PE11(
        .CLK(CLK), 
        .RST(RST || MAC_RST), 
        .opx(MX[10]), 
        .opy(MY[10]), 
        .out(MOUT[10])
    );
    
    SystolicMAC PE12(
        .CLK(CLK), 
        .RST(RST || MAC_RST), 
        .opx(MX[11]), 
        .opy(MY[11]), 
        .out(MOUT[11])
    );
    
    SystolicMAC PE13(
        .CLK(CLK), 
        .RST(RST || MAC_RST), 
        .opx(MX[12]), 
        .opy(MY[12]), 
        .out(MOUT[12])
    );
    
    SystolicMAC PE14(
        .CLK(CLK), 
        .RST(RST || MAC_RST), 
        .opx(MX[13]), 
        .opy(MY[13]), 
        .out(MOUT[13])
    );
    
    SystolicMAC PE15(
        .CLK(CLK), 
        .RST(RST || MAC_RST), 
        .opx(MX[14]), 
        .opy(MY[14]), 
        .out(MOUT[14])
    );
    
    SystolicMAC PE16(
        .CLK(CLK), 
        .RST(RST || MAC_RST), 
        .opx(MX[15]), 
        .opy(MY[15]), 
        .out(MOUT[15])
    );    
    
    always_ff @(posedge CLK) begin
        if(en) begin
            MAC_RST = 0;
            case(cycle)
                4'd0: begin
                    //Set Words
                    A0 = A;
                    B0 = B;
                    
                    //Set/Unset PEs
                    MX[0] = A0[31:24]; MY[0] = B0[31:24];               
                    MX[1] = 8'b0; MY[1] = 8'b0;     
                    MX[2] = 8'b0; MY[2] = 8'b0;     
                    MX[3] = 8'b0; MY[3] = 8'b0;     
                    MX[4] = 8'b0; MY[4] = 8'b0;     
                    MX[5] = 8'b0; MY[5] = 8'b0;     
                    MX[6] = 8'b0; MY[6] = 8'b0;     
                    MX[7] = 8'b0; MY[7] = 8'b0;     
                    MX[8] = 8'b0; MY[8] = 8'b0;     
                    MX[9] = 8'b0; MY[9] = 8'b0;     
                    MX[10] = 8'b0; MY[10] = 8'b0;     
                    MX[11] = 8'b0; MY[11] = 8'b0;     
                    MX[12] = 8'b0; MY[12] = 8'b0;     
                    MX[13] = 8'b0; MY[13] = 8'b0;     
                    MX[14] = 8'b0; MY[14] = 8'b0;     
                    MX[15] = 8'b0; MY[15] = 8'b0;     
                end
                4'd1: begin
                    //Set Words
                    A1 = A;
                    B1 = B;
                    
                    //Set/Unset PEs
                    MX[0] = A0[23:16]; MY[0] = B1[31:24];
                    MX[1] = A0[31:24]; MY[1] = B0[23:16];
                    MX[4] = A1[31:24]; MY[4] = B0[31:24];                  
                end
                4'd2: begin
                    //Set Words
                    A2 = A;
                    B2 = B;
                    
                    //Set/Unset PEs
                    MX[0] = A0[15:8]; MY[0] = B2[31:24];
                    MX[1] = A0[23:16]; MY[1] = B1[23:16];
                    MX[4] = A1[23:16]; MY[4] = B1[31:24]; 
                    MX[2] = A0[31:24]; MY[2] = B0[15:8];
                    MX[5] = A1[31:24]; MY[5] = B0[23:16];
                    MX[8] = A2[31:24]; MY[8] = B0[31:24];
                end
                4'd3: begin
                    //Set Words
                    A3 = A;
                    B3 = B;
                    
                    //Set/Unset PEs
                    MX[0] = A0[7:0]; MY[0] = B3[31:24];
                    MX[1] = A0[15:8]; MY[1] = B2[23:16];
                    MX[4] = A1[15:8]; MY[4] = B2[31:24];
                    MX[2] = A0[23:16]; MY[2] = B1[15:8];
                    MX[5] = A1[23:16]; MY[5] = B1[23:16];
                    MX[8] = A2[23:16]; MY[8] = B1[31:24];
                    MX[3] = A0[31:24]; MY[3] = B0[7:0];
                    MX[6] = A1[31:24]; MY[6] = B0[15:8];
                    MX[9] = A2[31:24]; MY[9] = B0[23:16];
                    MX[12] = A3[31:24]; MY[12] = B0[31:24];
                end
                4'd4: begin
                    //Set/Unset PEs
                    MX[0] = 8'b0; MY[0] = 8'b0;
                    MX[1] = A0[7:0]; MY[1] = B3[23:16];
                    MX[4] = A1[7:0]; MY[4] = B3[31:24]; 
                    MX[2] = A0[15:8]; MY[2] = B2[15:8];
                    MX[5] = A1[15:8]; MY[5] = B2[23:16];
                    MX[8] = A2[15:8]; MY[8] = B2[31:24];
                    MX[3] = A0[23:16]; MY[3] = B1[7:0];
                    MX[6] = A1[23:16]; MY[6] = B1[15:8];
                    MX[9] = A2[23:16]; MY[9] = B1[23:16];
                    MX[12] = A3[23:16]; MY[12] = B1[31:24];
                    MX[7] = A1[31:24]; MY[7] = B0[7:0];
                    MX[10] = A2[31:24]; MY[10] = B0[15:8];
                    MX[13] = A3[31:24]; MY[13] = B0[23:16];
                end
                4'd5: begin
                    //Set/Unset PEs
                    MX[1] = 8'b0; MY[1] = 8'b0;
                    MX[4] = 8'b0; MY[4] = 8'b0; 
                    MX[2] = A0[7:0]; MY[2] = B3[15:8];
                    MX[5] = A1[7:0]; MY[5] = B3[23:16];
                    MX[8] = A2[7:0]; MY[8] = B3[31:24];
                    MX[3] = A0[15:8]; MY[3] = B2[7:0];
                    MX[6] = A1[15:8]; MY[6] = B2[15:8];
                    MX[9] = A2[15:8]; MY[9] = B2[23:16];
                    MX[12] = A3[15:8]; MY[12] = B2[31:24];
                    MX[7] = A1[23:16]; MY[7] = B1[7:0];
                    MX[10] = A2[23:16]; MY[10] = B1[15:8];
                    MX[13] = A3[23:16]; MY[13] = B1[23:16];
                    MX[11] = A2[31:24]; MY[11] = B0[7:0]; 
                    MX[14] = A3[31:24]; MY[14] = B0[15:8];
                end
                4'd6: begin
                    //Set/Unset PEs
                    MX[2] = 8'b0; MY[2] = 8'b0;
                    MX[5] = 8'b0; MY[5] = 8'b0;
                    MX[8] = 8'b0; MY[8] = 8'b0;
                    MX[3] = A0[7:0]; MY[3] = B3[7:0];
                    MX[6] = A1[7:0]; MY[6] = B3[15:8];
                    MX[9] = A2[7:0]; MY[9] = B3[23:16];
                    MX[12] = A3[7:0]; MY[12] = B3[31:24];
                    MX[7] = A1[15:8]; MY[7] = B2[7:0];
                    MX[10] = A2[15:8]; MY[10] = B2[15:8];
                    MX[13] = A3[15:8]; MY[13] = B2[23:16];
                    MX[11] = A2[23:16]; MY[11] = B1[7:0]; 
                    MX[14] = A3[23:16]; MY[14] = B1[15:8];
                    MX[15] = A3[31:24]; MY[15] = B0[7:0];
                end
                4'd7: begin
                    //Set/Unset PEs
                    MX[3] = 8'b0; MY[3] = 8'b0;
                    MX[6] = 8'b0; MY[6] = 8'b0;
                    MX[9] = 8'b0; MY[9] = 8'b0;
                    MX[12] = 8'b0; MY[12] = 8'b0;
                    MX[7] = A1[7:0]; MY[7] = B3[7:0];
                    MX[10] = A2[7:0]; MY[10] = B3[15:8];
                    MX[13] = A3[7:0]; MY[13] = B3[23:16];
                    MX[11] = A2[15:8]; MY[11] = B2[7:0]; 
                    MX[14] = A3[15:8]; MY[14] = B2[15:8];
                    MX[15] = A3[23:16]; MY[15] = B1[7:0];
                end
                4'd8: begin
                    //Set/Unset PEs
                    MX[7] = 8'b0; MY[7] = 8'b0;
                    MX[10] = 8'b0; MY[10] = 8'b0;
                    MX[13] = 8'b0; MY[13] = 8'b0;
                    MX[11] = A2[7:0]; MY[11] = B3[7:0]; 
                    MX[14] = A3[7:0]; MY[14] = B3[15:8];
                    MX[15] = A3[15:8]; MY[15] = B2[7:0];
                end
                4'd9: begin
                    //Set/Unset PEs
                    MX[11] = 8'b0; MY[11] = 8'b0; 
                    MX[14] = 8'b0; MY[14] = 8'b0;
                    MX[15] = A3[7:0]; MY[15] = B3[7:0];
                end
                4'd10: begin
                    //Set/Unset PEs
                    MX[15] = 8'b0; MY[15] = 8'b0;
                end
                default: begin
                end
            endcase
        end else begin
            MAC_RST = 1;
        end
    end
        
    MUX16 MUX(
        .A(MOUT[0]), .B(MOUT[1]), .C(MOUT[2]), .D(MOUT[3]),
        .E(MOUT[4]), .F(MOUT[5]), .G(MOUT[6]), .H(MOUT[7]),
        .I(MOUT[8]), .J(MOUT[9]), .K(MOUT[10]), .L(MOUT[11]),
        .M(MOUT[12]), .N(MOUT[13]), .O(MOUT[14]), .P(MOUT[15]),
        .SEL1(PE_SEL1), .SEL2(PE_SEL2),
        .OUT1(R1), .OUT2(R2)
    );
    

    
endmodule