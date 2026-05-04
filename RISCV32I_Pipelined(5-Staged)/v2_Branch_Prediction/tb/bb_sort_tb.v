`timescale 1ns / 1ps

module bb_sort_tb();

    reg clk;
    reg rst;

    wire [15:0] disp;

    risc_processor uut (
        .clk(clk),
        .rst(rst),
        .switch(2'b00),
        .disp(disp)
    );

    // -------------------------------------------------
    // CLOCK
    // -------------------------------------------------

    always #5 clk = ~clk;

    // -------------------------------------------------
    // RESET
    // -------------------------------------------------

    initial begin
        clk = 0;
        rst = 1;

        #20;
        rst = 0;

        // timeout
        #30000;

        $display("\nTIMEOUT");
        $finish;
    end

    // -------------------------------------------------
    // MAIN MONITOR
    // -------------------------------------------------

    always @(posedge clk) begin
        #1;

        $display(
            "T=%0t | PC=%0d | INS=%h | x1=%0d x2=%0d x3=%0d x4=%0d | x6=%0d x7=%0d | DISP=%0d",
            $time,

            // PC
            uut.datapath_inst.IF_Stage_inst.pc_net,

            // current instruction
            uut.datapath_inst.instruction_ID,

            // registers
            uut.datapath_inst.reg_file_inst.register_file[1],
            uut.datapath_inst.reg_file_inst.register_file[2],
            uut.datapath_inst.reg_file_inst.register_file[3],
            uut.datapath_inst.reg_file_inst.register_file[4],

            // compare values
            uut.datapath_inst.reg_file_inst.register_file[6],
            uut.datapath_inst.reg_file_inst.register_file[7],

            disp
        );

        // -------------------------------------------------
        // MEMORY CONTENTS
        // -------------------------------------------------

        $display(
            "MEM: [%0d %0d %0d %0d %0d %0d]",
            uut.datapath_inst.MEM_Stage_inst.data_mem_inst.mem[0],
            uut.datapath_inst.MEM_Stage_inst.data_mem_inst.mem[1],
            uut.datapath_inst.MEM_Stage_inst.data_mem_inst.mem[2],
            uut.datapath_inst.MEM_Stage_inst.data_mem_inst.mem[3],
            uut.datapath_inst.MEM_Stage_inst.data_mem_inst.mem[4],
            uut.datapath_inst.MEM_Stage_inst.data_mem_inst.mem[5]
        );

        // -------------------------------------------------
        // HALT DETECTION
        // -------------------------------------------------

        if (uut.datapath_inst.instruction_ID == 32'h0000007F) begin

            $display("\nHALT DETECTED");

            $display(
                "FINAL ARRAY: [%0d %0d %0d %0d %0d]",
                uut.datapath_inst.MEM_Stage_inst.data_mem_inst.mem[1],
                uut.datapath_inst.MEM_Stage_inst.data_mem_inst.mem[2],
                uut.datapath_inst.MEM_Stage_inst.data_mem_inst.mem[3],
                uut.datapath_inst.MEM_Stage_inst.data_mem_inst.mem[4],
                uut.datapath_inst.MEM_Stage_inst.data_mem_inst.mem[5]
            );

            $finish;
        end
    end

endmodule