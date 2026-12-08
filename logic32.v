module logic32 (
    input  [31:0] A, B,
    output [31:0] and_out, or_out, nor_out
);
    assign and_out = A & B;
    assign or_out  = A | B;
    assign nor_out = ~(A | B);
endmodule