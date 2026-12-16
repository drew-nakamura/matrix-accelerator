`timescale 1ns / 1ps
//============================================================
// Module: DMEM (Data Memory)
// Author: Drew Nakamura
// Project: 5_Stage_Pipeline
//
// Description:
//   Data RAM for loads and stores (byte / half / word).
//   Word index is taken from the address minus the DMEM base.
//   
// Notes: This module was heavily influence by the memory module
//        written by the professors at Cal Poly SLO!
//        Primarily written by J. Callenes and P. Hummel.
//============================================================
// DMEM(
//     .CLK(),
//     .WE(),
//     .RDEN(),
//     .address(),
//     .data_in(),
//     .mem_data(),
//     .data_out()
// );

//For the cache implamentation, we need to hold 32 byte(8 word) registers

module DMEM #(
    parameter string MEM_FILE = "int8_matmul_dmem.mem"
    )
    (
    input logic CLK,
    input logic WE,
    input logic RDEN,
    input logic SYS_RDEN,
    input logic SYS_WE,
    input logic [31:0] address,
    input logic [31:0] sys_addr_one,
    input logic [31:0] sys_addr_two,
    input logic [31:0] data_in,
    input logic [31:0] sys_data_in_one,
    input logic [31:0] sys_data_in_two,
    input logic [2:0] mem_data,
    output logic [31:0] data_out,
    output logic [31:0] sys_data_out_one,
    output logic [31:0] sys_data_out_two

)   ;
    // True dual-port block RAM (2 ports max on 7-series BRAM).
    //   Port A: CPU, or systolic channel one while the systolic unit is using memory
    //   Port B: systolic channel two only
    // Byte enables replace the per-size case so Vivado sees the byte-write template.
    // Write mode is NO_CHANGE: the output register only updates on a read.

    logic [11:0] wordAddress, wordAddress_one, wordAddress_two;
    logic [1:0]  mem_size, byteOffset;
    logic [1:0]  buf_mem_size, buf_byteOffset;
    logic        mem_sign, buf_mem_sign;
    logic [31:0] memReadWord;

    logic        sys_portA;
    logic        enA, enB;
    logic [11:0] addrA;
    logic [3:0]  weA, weB;
    logic [31:0] dinA, doutA, doutB;
    logic [3:0]  cpu_be;
    logic [31:0] cpu_wdata;

    (* ram_style = "block" *)
    logic [31:0] memory[0:4095];

    initial begin
        $readmemh(MEM_FILE, memory);
    end

    assign mem_size   = mem_data[2:1];
    assign mem_sign   = mem_data[0];
    assign byteOffset = address[1:0];

    assign wordAddress     = 12'((address      - 32'h00010000) >> 2);
    assign wordAddress_one = 12'((sys_addr_one - 32'h00010000) >> 2);
    assign wordAddress_two = 12'((sys_addr_two - 32'h00010000) >> 2);

    // CPU store: which bytes to write, and the store data moved onto those byte lanes
    always_comb begin
        case ({mem_size, byteOffset})
            4'b0000: cpu_be = 4'b0001;   // sb
            4'b0001: cpu_be = 4'b0010;
            4'b0010: cpu_be = 4'b0100;
            4'b0011: cpu_be = 4'b1000;
            4'b0100: cpu_be = 4'b0011;   // sh
            4'b0101: cpu_be = 4'b0110;
            4'b0110: cpu_be = 4'b1100;
            4'b1000: cpu_be = 4'b1111;   // sw
            default: cpu_be = 4'b0000;   // unsupported size / offset
        endcase
    end
    assign cpu_wdata = data_in << {byteOffset, 3'b000};

    // Port A: the systolic unit gets priority while it is reading or writing
    assign sys_portA = SYS_WE | SYS_RDEN;
    assign addrA = sys_portA ? wordAddress_one : wordAddress;
    assign dinA  = SYS_WE    ? sys_data_in_one : cpu_wdata;
    assign weA   = SYS_WE    ? 4'b1111 : (WE ? cpu_be : 4'b0000);
    assign enA   = sys_portA | WE | RDEN;

    // Port B: systolic channel two
    assign weB = {4{SYS_WE}};
    assign enB = SYS_WE | SYS_RDEN;

    always_ff @(posedge CLK) begin
        if (enA) begin
            if (weA != 4'b0000) begin
                for (int i = 0; i < 4; i++)
                    if (weA[i]) memory[addrA][i*8 +: 8] <= dinA[i*8 +: 8];
            end else begin
                doutA <= memory[addrA];
            end
        end
    end

    always_ff @(posedge CLK) begin
        if (enB) begin
            if (weB != 4'b0000) begin
                for (int i = 0; i < 4; i++)
                    if (weB[i]) memory[wordAddress_two][i*8 +: 8] <= sys_data_in_two[i*8 +: 8];
            end else begin
                doutB <= memory[wordAddress_two];
            end
        end
    end

    // Load formatting info for the CPU, captured with the read
    always_ff @(posedge CLK) begin
        if (RDEN && !sys_portA) begin
            buf_mem_size   <= mem_size;
            buf_mem_sign   <= mem_sign;
            buf_byteOffset <= byteOffset;
        end
    end

    assign memReadWord      = doutA;
    assign sys_data_out_one = doutA;
    assign sys_data_out_two = doutB;

    // Size / sign-extend the registered word using mem_data + byte offset
    always_comb begin
        case ({buf_mem_sign, buf_mem_size, buf_byteOffset})
            5'b00011: data_out = {{24{memReadWord[31]}}, memReadWord[31:24]};  // signed byte
            5'b00010: data_out = {{24{memReadWord[23]}}, memReadWord[23:16]};
            5'b00001: data_out = {{24{memReadWord[15]}}, memReadWord[15:8]};
            5'b00000: data_out = {{24{memReadWord[7]}},  memReadWord[7:0]};

            5'b00110: data_out = {{16{memReadWord[31]}}, memReadWord[31:16]};  // signed half
            5'b00101: data_out = {{16{memReadWord[23]}}, memReadWord[23:8]};
            5'b00100: data_out = {{16{memReadWord[15]}}, memReadWord[15:0]};

            5'b01000: data_out = memReadWord;                                  // word

            5'b10011: data_out = {24'd0, memReadWord[31:24]};                  // unsigned byte
            5'b10010: data_out = {24'd0, memReadWord[23:16]};
            5'b10001: data_out = {24'd0, memReadWord[15:8]};
            5'b10000: data_out = {24'd0, memReadWord[7:0]};

            5'b10110: data_out = {16'd0, memReadWord[31:16]};                  // unsigned half
            5'b10101: data_out = {16'd0, memReadWord[23:8]};
            5'b10100: data_out = {16'd0, memReadWord[15:0]};

            default:  data_out = 32'b0;   // unsupported size / byte offset
        endcase
    end
endmodule 
