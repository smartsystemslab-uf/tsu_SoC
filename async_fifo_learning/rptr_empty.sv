module rptr_empty #(
  parameter ADDR_WIDTH = 4,
  parameter DATA_WIDTH = 8
)(
  input  logic                  rclk,
  input  logic                  rrst_n,
  input  logic                  rinc,               // pop request
  input  logic [ADDR_WIDTH:0]   wptr_gray_sync,     // synced write pointer
  output logic [ADDR_WIDTH-1:0] raddr,              // to RAM
  output logic [ADDR_WIDTH:0]   rptr_gray,          // read pointer (current head)
  output logic                  rempty,             // FWFT empty = NOT out_valid
  input  logic [DATA_WIDTH-1:0]            mem_q,              // RAM registered output (DATA_WIDTH-wide)
  output logic [DATA_WIDTH-1:0]            rdata               // FWFT output register (DATA_WIDTH-wide)
);

  logic [ADDR_WIDTH:0] rptr_bin, rptr_bin_next;
  logic [ADDR_WIDTH:0] rptr_gray_next;

  // output register w/ valid
  logic                out_valid, out_valid_next;
  logic [DATA_WIDTH-1:0]          out_data_next;

  // local not empty
  wire fifo_has_data_now   = (rptr_gray != wptr_gray_sync);
  wire [ADDR_WIDTH:0] rptr_bin_plus1 = rptr_bin + 1'b1;
  wire [ADDR_WIDTH:0] rptr_gray_plus1 = (rptr_bin_plus1 >> 1) ^ rptr_bin_plus1;
  wire fifo_has_data_after_pop = (rptr_gray_plus1 != wptr_gray_sync);

  // addr to RAM for next fetch:
  // - if no output word, fetch current head (rptr_bin)
  // - if popping existing output, prefetch next head (rptr_bin+1)
  assign raddr = (!out_valid) ? rptr_bin[ADDR_WIDTH-1:0]
                              : rptr_bin_plus1[ADDR_WIDTH-1:0];

  // pointer only advances on real POP (consumer takes current output)
  assign rptr_bin_next  = rptr_bin + (rinc && out_valid);
  assign rptr_gray_next = (rptr_bin_next >> 1) ^ rptr_bin_next;

  // prefetch policy for registered RAM (1-cycle latency):
  //  - prefetch when no output but FIFO has data
  //  - prefetch on the same cycle as a POP if more data after POP
  wire prefetch_now = (!out_valid && fifo_has_data_now) ||
                      (rinc && out_valid && fifo_has_data_after_pop);

  // out_valid/update sequencing:
  //  - when prefetch fires, mem_q arrives next rclk; latch into rdata then raise/keep out_valid
  //  - if POP and no more data, clear out_valid on next cycle
  always_ff @(posedge rclk or negedge rrst_n) begin
    if (!rrst_n) begin
      rptr_bin   <= '0;
      rptr_gray  <= '0;
      rdata      <= '0;
      out_valid  <= 1'b0;
    end else begin
      rptr_bin  <= rptr_bin_next;
      rptr_gray <= rptr_gray_next;

      // capture RAM output one cycle after prefetch
      if (prefetch_now) begin
        // raddr presented this cycle; mem_q will be valid NEXT cycle
        // to model the 1-cycle latency, register mem_q every cycle and qualify by a 1-cycle delayed prefetch
      end
    end
  end

  // one cycle delayed qualifier for mem_q commit
  logic prefetch_d;
  always_ff @(posedge rclk or negedge rrst_n) begin
    if (!rrst_n) begin
      prefetch_d <= 1'b0;
    end else begin
      prefetch_d <= prefetch_now;
      if (prefetch_d) begin
        rdata     <= mem_q;     // mem_q corresponds to previous cycle's raddr
        out_valid <= 1'b1;
      end else if (rinc && out_valid && !fifo_has_data_after_pop) begin
        out_valid <= 1'b0;      // consumed last word; no refill
      end
    end
  end

  // FWFT empty is no valid output word buffered
  assign rempty = ~out_valid;

endmodule
