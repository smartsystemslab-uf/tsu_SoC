module wptr_full #(parameter ADDR_WIDTH=4)(
  input  logic                wclk,
  input  logic                wrst_n,     // active-low
  input  logic                winc,
  input  logic [ADDR_WIDTH:0] rptr_gray_sync,
  output logic [ADDR_WIDTH-1:0] waddr,
  output logic [ADDR_WIDTH:0]   wptr_gray,
  output logic                  wfull
);
  logic [ADDR_WIDTH:0] wptr_bin, wptr_bin_next;
  logic [ADDR_WIDTH:0] wptr_gray_next;
  logic                wfull_next;

  assign waddr          = wptr_bin[ADDR_WIDTH-1:0];
  assign wptr_bin_next  = wptr_bin + (winc && !wfull);
  assign wptr_gray_next = (wptr_bin_next >> 1) ^ wptr_bin_next;

  wire [ADDR_WIDTH:0] rptr_gray_sync_inv =
    {~rptr_gray_sync[ADDR_WIDTH:ADDR_WIDTH-1], rptr_gray_sync[ADDR_WIDTH-2:0]};
  assign wfull_next = (wptr_gray_next == rptr_gray_sync_inv);

  always_ff @(posedge wclk or negedge wrst_n) begin
    if (!wrst_n) begin
      wptr_bin  <= '0;
      wptr_gray <= '0;
      wfull     <= 1'b0;
    end else begin
      wptr_bin  <= wptr_bin_next;
      wptr_gray <= wptr_gray_next;
      wfull     <= wfull_next;
    end
  end
endmodule
