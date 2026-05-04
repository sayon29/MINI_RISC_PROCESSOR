`timescale 1ns / 1ps

module halt_control(output reg w_en_disp,
                    input wire [31:0] instruction
                    );
          
    wire [6:0] opcode;
    assign opcode = instruction[6:0];
              
    always@(instruction)begin 
        if(opcode==7'b1111111) w_en_disp<=1;
        else w_en_disp<=0;        
    end                     
endmodule