`timescale 1ns / 1ps

module risc_processor(
    input  wire        clk,
    input  wire        rst,
    input  wire [1:0]  switch,
    output wire [15:0] disp
    
);

    // Internal Wires
    wire [31:0] alu_result;
    reg [31:0] alu_res_reg;
    wire [31:0] npc;
    wire [31:0] instruction;
    wire        reg_write_en, muxA_con, muxB_con, dest_reg_sel;
    wire [3:0]  alu_op, mem_write_en;
    wire [1:0]  mux_writeback_con;
    //wire        alu_overflow;
    wire        mem_enable;
    wire [31:0] rd_data_out;
    reg [15:0] clk_reg;
    reg [15:0] clks = 0;
    
    wire flush_if;
    wire flush_id;
    wire freeze;
    
    reg [15:0] stalls = 0;
    reg [15:0] stall_reg;
    
    wire [16:0] inst_exec;
    
    assign inst_exec = clk_reg - stall_reg;
    
    always@(posedge clk or posedge rst) begin
        if(rst) clks <= 0;
        else begin
            clks <= clks + 1;
            if(clks > 1) stalls <= stalls + freeze + flush_if + flush_id;
        end
    end
    
    wire halt_control;
    
    always@(halt_control) begin
        if(halt_control == 1) begin 
            alu_res_reg <= alu_result;
            clk_reg <= clks;
            stall_reg <= stalls;
        end
    end
    
    assign disp = (switch==0) ? alu_res_reg[15:0] : 
                  (switch==1) ? clk_reg :
                  (switch==2) ? stall_reg : inst_exec;
    
    // 1. Datapath 
    datapath datapath_inst(
        .clk(clk),
        .rst(rst),
        .reg_write_en(reg_write_en),
        .muxA_con(muxA_con),
        .muxB_con(muxB_con),
        .alu_op(alu_op),
        .mem_write_en(mem_write_en),
        .mux_writeback_con(mux_writeback_con),
        .instruction_ID(instruction), 
        //.alu_overflow(alu_overflow),
        .mem_enable(mem_enable),
        .alu_result(alu_result),
        .flush_if(flush_if),
        .flush_id(flush_id),
        .freeze(freeze)
        
    );

    // 2. Control Unit
    control_unit control_inst (
        .clk(clk),
        .rst(rst),
        .instruction(instruction), 
        .reg_write_en(reg_write_en),
        .muxA_con(muxA_con),
        .muxB_con(muxB_con),
        .alu_op(alu_op),
        .mem_write_en(mem_write_en),
        .mux_writeback_con(mux_writeback_con),
        .mem_enable(mem_enable),
        .w_en_disp(halt_control)
    );
    
endmodule