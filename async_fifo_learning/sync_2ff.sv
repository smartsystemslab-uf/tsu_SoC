module sync_2ff #(parameter WIDTH=1)(
  input  logic             clk,
  input  logic             rst_n,     // active-low
  input  logic [WIDTH-1:0] data_in,
  output logic [WIDTH-1:0] data_out
);
  logic [WIDTH-1:0] s1;
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      s1       <= '0;
      data_out <= '0;
    end else begin
      s1       <= data_in;
      data_out <= s1;
    end
  end
endmodule
