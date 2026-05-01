module risc_processor(
    input  wire        clk,
    input  wire        rst,
    input  wire     switch,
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
    wire        alu_overflow;
    wire        mem_enable;
    wire [31:0] rd_data_out;
    reg [15:0] clk_reg;
    reg [15:0] clks = 0;
    
    always@(posedge clk) begin
        clks <= clks + 1;
    end
    
    wire halt_control;
    
    always@(halt_control) begin
        if(halt_control == 1) begin 
            alu_res_reg <= alu_result;
            clk_reg <= clks;
        end
    end
    
    assign disp = (switch==1) ? clk_reg : alu_res_reg[15:0];
    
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
        .alu_overflow(alu_overflow),
        .mem_enable(mem_enable),
        .alu_result(alu_result)
        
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