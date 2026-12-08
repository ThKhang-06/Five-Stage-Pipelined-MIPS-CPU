module JumpAddr (input [3:0] PC_top4, input [25:0] Target, output [31:0] JumpAddr);
    assign JumpAddr = {PC_top4, Target, 2'b00};
endmodule