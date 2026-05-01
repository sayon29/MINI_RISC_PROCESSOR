`timescale 1ns / 1ps

module dataforwarding_control(
    input [31:0] instruction,
    input [4:0]  rd_addr_EX,
    input [4:0]  rd_addr_MEM,
    input [4:0]  rd_addr_WB,
    input        reg_write_en_EX,
    input        reg_write_en_MEM,
    input        reg_write_en_WB,
    input [3:0]  mem_write_en_EX, // High if writing to memory (Store)
    input        mem_enable_EX,   // High if accessing memory (Load/Store)
    output reg [1:0] fwd_con3,    // RS1 Forwarding (01: EX, 10: MEM)
    output reg [1:0] fwd_con4,    // RS2 Forwarding (01: EX, 10: MEM)
    output reg   fwd_con1,        // RS1 Forwarding from WB (1: WB)
    output reg   fwd_con2,        // RS2 Forwarding from WB (1: WB)
    output reg   flush_ID,
    output reg   freeze_PC,
    output reg   freeze_IF 
);

    // --- 1. Extract Fields ---
    wire [6:0] opcode   = instruction[6:0];
    wire [4:0] rs1_addr = instruction[19:15];
    wire [4:0] rs2_addr = instruction[24:20];

    // --- 2. Parallel Opcode Decoding ---
    // Instead of a case statement, these resolve in 1-2 LUT levels.
    wire uses_rs1 = (opcode == 7'b0100011) || (opcode == 7'b0110011) || 
                    (opcode == 7'b1100011) || (opcode == 7'b0000011) || 
                    (opcode == 7'b0010011) || (opcode == 7'b1100111);

    wire uses_rs2 = (opcode == 7'b0100011) || (opcode == 7'b0110011) || 
                    (opcode == 7'b1100011);

    // --- 3. Parallel Address Matching ---
    // Pre-calculating matches removes nested "if" latency.
    wire match_rs1_ex  = (rs1_addr == rd_addr_EX)  && (rd_addr_EX != 0);
    wire match_rs1_mem = (rs1_addr == rd_addr_MEM) && (rd_addr_MEM != 0);
    wire match_rs1_wb  = (rs1_addr == rd_addr_WB)  && (rd_addr_WB != 0);

    wire match_rs2_ex  = (rs2_addr == rd_addr_EX)  && (rd_addr_EX != 0);
    wire match_rs2_mem = (rs2_addr == rd_addr_MEM) && (rd_addr_MEM != 0);
    wire match_rs2_wb  = (rs2_addr == rd_addr_WB)  && (rd_addr_WB != 0);

    // Load-Use Hazard Detection: EX stage is a LOAD, and current ID instruction needs that reg.
    wire is_load_ex    = (mem_enable_EX && mem_write_en_EX == 4'b0000); 
    wire load_stall    = is_load_ex && ((uses_rs1 && match_rs1_ex) || (uses_rs2 && match_rs2_ex));

    // --- 4. Forwarding & Stall Logic ---
    always @(*) begin
        // Defaults
        fwd_con1  = 0;
        fwd_con2  = 0;
        fwd_con3  = 2'b00;
        fwd_con4  = 2'b00;
        
        // Hazard Control
        flush_ID  = load_stall;
        freeze_PC = load_stall;
        freeze_IF = load_stall;

        // RS1 Forwarding Priority: EX > MEM > WB
        if (uses_rs1) begin
            if (reg_write_en_EX && match_rs1_ex) 
                fwd_con3 = 2'b01;
            else if (reg_write_en_MEM && match_rs1_mem) 
                fwd_con3 = 2'b10;
            else if (reg_write_en_WB && match_rs1_wb) 
                fwd_con1 = 1'b1;
        end

        // RS2 Forwarding Priority: EX > MEM > WB
        if (uses_rs2) begin
            if (reg_write_en_EX && match_rs2_ex) 
                fwd_con4 = 2'b01;
            else if (reg_write_en_MEM && match_rs2_mem) 
                fwd_con4 = 2'b10;
            else if (reg_write_en_WB && match_rs2_wb) 
                fwd_con2 = 1'b1;
        end
    end

endmodule