module Zero_Extend (input [15:0] Imm, output [31:0] Out);
    assign Out = {16'b0, Imm};
endmodule