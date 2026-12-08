module Sign_Extend (input [15:0] Imm, output [31:0] Out);
    assign Out = {{16{Imm[15]}}, Imm};
endmodule