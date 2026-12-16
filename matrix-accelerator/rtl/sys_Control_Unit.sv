`timescale 1ps/1ps

/*
  How to Use:
  Load start of mat A addr to 0x11001004
  Load start if mat B addr to 0x11001008
  Load outpout mat addr to    0x1100100C
  Load any value to           0x11001000 to begin 
*/

// sys_Control_Unit(
//     .CLK(),
//     .RST(),
//     .WE(),
//     .data_in(),
//     .addr(),
//     .dmem_addr_one(),
//     .dmem_addr_two(),
//     .PE_SEL1(),
//     .PE_SEL2(),
//     .DMEM_WE(),
//     .DMEM_RDEN(),
//     .EN(),
//     .CPU_STALL()
// )

module sys_Control_Unit(
    input logic CLK,
    input RST,
    input logic WE,
    input logic [31:0] data_in,
    input logic [31:0] addr,
    output logic [31:0] dmem_addr_one,
    output logic [31:0] dmem_addr_two,
    output logic [3:0] PE_SEL1,
    output logic [3:0] PE_SEL2,
    output logic DMEM_WE,
    output logic DMEM_RDEN,
    output logic EN,
    output logic CPU_STALL
    );

    logic [31:0] registers [0:3];
    logic [1:0] write_addr;
    logic reset, ready, mem_done, START, reg_hit;
    //Register Map 
    /*
    1: Control Register: If sent 1, begin
    2: Input Matrix Address: Address of the input Matrix
    3: Output Matrix Address
    */
    always_comb begin
        reg_hit = 1'b1;
        write_addr = 2'd0;
        case(addr[3:0])
            4'd0: write_addr = 2'd0;
            4'd4: write_addr = 2'd1;
            4'd8: write_addr = 2'd2;
            4'd12:write_addr = 2'd3;
            default: reg_hit = 1'b0;
        endcase
    end
    assign START = |registers[0];
    
    always_ff @(posedge CLK) begin
        if(reset) registers[0] <= '0;
        else if(WE && reg_hit) begin 
            registers[write_addr] <= data_in;
        end
    end

    
    //===============FSM AREA==============
    //Reading/Writing FSM
    typedef enum logic [2:0] {
        M_IDLE,
        READ_BUF,
        READ_MAIN,
        READ_END,
        WAIT,
        WRITE,
        MEM_DONE     
    } read_write_state_t;

    //Computation FSM
    typedef enum logic [2:0] {
        IDLE,
        FIRST_BUF,
        SYS_COMPUTE,
        WAIT_WB,
        DONE
    } compute_state_t;

    read_write_state_t MEM_PS, MEM_NS;
    compute_state_t C_PS, C_NS;

    always_ff @(posedge CLK)begin
        if(RST) begin
            MEM_PS <= M_IDLE;
            C_PS <= IDLE; 
        end
        else begin
            MEM_PS <= MEM_NS;
            C_PS <= C_NS;
        end
    end


    logic write_count_reset, wait_count_reset, read_count_reset;
    logic [3:0] write_count;
    logic [2:0] wait_count;
    logic [1:0] read_count;

    always_ff @(posedge CLK) begin
        if(wait_count_reset) wait_count <= '0;
        else wait_count <= wait_count + 1'b1;
        if(write_count_reset) write_count <= '0;
        else write_count <= write_count + 1'b1;
        if(read_count_reset) read_count <= '0;
        else read_count <= read_count + 1'b1;
    end
    //READ AND WRITE FSM
    always_comb begin
        DMEM_RDEN = 1'b0;
        DMEM_WE = 1'b0;
        mem_done = 1'b0;

        write_count_reset = 1'b0;
        wait_count_reset = 1'b0;
        read_count_reset = 1'b0;

        dmem_addr_one = registers[1];
        dmem_addr_two = registers[2];
        case(MEM_PS)
        M_IDLE:begin
            if(START) begin
                MEM_NS = READ_BUF;
                read_count_reset = 1'b1;
            end
            else begin
                MEM_NS = M_IDLE;
            end
        end
        READ_BUF: begin
            DMEM_RDEN = 1'b1;
            MEM_NS = READ_MAIN;
        end
        READ_MAIN: begin
            dmem_addr_one = registers[1] + {read_count, 2'b00}; //incrament 4
            dmem_addr_two = registers[2] + {read_count, 2'b00};
            DMEM_RDEN = 1'b1;
            if(read_count == 2'd3) MEM_NS = READ_END;
            else MEM_NS = READ_MAIN;
        end

        READ_END: begin
            DMEM_RDEN = 1'b0;
            MEM_NS = WAIT;
            wait_count_reset = 1'b1;
        end

        WAIT: begin
            wait_count_reset = 1'b0;
            if(wait_count == 3'd5) begin
                MEM_NS = WRITE;
                write_count_reset = 1'b1;
            end
            else MEM_NS = WAIT;
        end
        WRITE: begin
            write_count_reset = 1'b0;
            DMEM_WE = 1'b1;
            dmem_addr_one = registers[3] +  {PE_SEL1, 2'b00};
            dmem_addr_two = registers[3] +  {PE_SEL2, 2'b00};
            if(write_count == 4'd7) MEM_NS = MEM_DONE;
            else MEM_NS = WRITE;
        end
        MEM_DONE: begin
            mem_done = 1'b1;
            MEM_NS = M_IDLE;
        end 
        default: MEM_NS = M_IDLE;
        endcase
    end

    always_comb begin//PE SEL SELECT
        case(write_count[2:0])
        3'd0: PE_SEL1 = 4'd0;
        3'd1: PE_SEL1 = 4'd4;
        3'd2: PE_SEL1 = 4'd2;
        3'd3: PE_SEL1 = 4'd8;
        3'd4: PE_SEL1 = 4'd6;
        3'd5: PE_SEL1 = 4'd12;
        3'd6: PE_SEL1 = 4'd10;
        3'd7: PE_SEL1 = 4'd14;
        endcase

        PE_SEL2 = PE_SEL1 + 1'b1; // plus 1 of the PEsel 1
    end

    //Compute FSM
    // Mealy machine, only the first state has mealy out
    always_comb begin
        EN = 1'b0;
        CPU_STALL = 1'b0;
        reset = 1'b0;

        case(C_PS)
        IDLE: begin
            if(START) begin
                reset = 1'b1;
                CPU_STALL = 1'b1;
                C_NS = FIRST_BUF;
            end
            else begin
                CPU_STALL = 1'b0;
                C_NS = IDLE;
            end
        end

        FIRST_BUF: begin
            CPU_STALL = 1'b1;
            C_NS = SYS_COMPUTE;
        end

        SYS_COMPUTE: begin
            EN = 1'b1;
            CPU_STALL = 1'b1;
            C_NS = WAIT_WB;
        end

        WAIT_WB: begin
            EN = 1'b1;
            CPU_STALL = 1'b1;
            if(mem_done) C_NS = DONE;
            else C_NS = WAIT_WB;
        end

        DONE: begin
            C_NS = IDLE;
        end
        default: C_NS = IDLE;
        endcase
    end
endmodule