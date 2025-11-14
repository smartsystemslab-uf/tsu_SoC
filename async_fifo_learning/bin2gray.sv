module bin2gray #(
    parameter WIDTH = 4
)(
    input  logic [WIDTH-1:0] binary,
    output logic [WIDTH-1:0] gray
);

    assign gray = (binary >> 1) ^ binary;

endmodule
