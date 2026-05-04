`timescale 1ns / 1ps

module instruction_mem(
    output reg [31:0] out,
    input clk,
    input [31:0] addr,
    input flush,
    input freeze,
    input rst
);

(* ram_style = "block" *) reg [31:0] mem [0:127];

initial begin
    $readmemh("program.mem", mem);
end

always @(posedge clk) begin

    if (rst)
        out <= 32'b0;

    else if (flush)
        out <= 32'b0;

    else if (!freeze)
        out <= mem[addr[6:0]];

end

endmodule