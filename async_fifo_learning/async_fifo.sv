module async_fifo #(
    parameter DATA_WIDTH = 8,
    parameter ADDR_WIDTH = 4
)(
    // write clock domain
    input  logic                  wclk,
    input  logic                  wrst_n,
    input  logic                  winc,
    input  logic [DATA_WIDTH-1:0] wdata,
    output logic                  wfull,
    
    // read clock domain
    input  logic                  rclk,
    input  logic                  rrst_n,
    input  logic                  rinc,
    output logic [DATA_WIDTH-1:0] rdata,
    output logic                  rempty
);

    // internal signals
    logic [ADDR_WIDTH-1:0] waddr, raddr;
    logic [ADDR_WIDTH:0]   wptr_gray, rptr_gray;
    logic [ADDR_WIDTH:0]   wptr_gray_sync, rptr_gray_sync;
    
    // dual-port memory
    fifo_mem #(
        .DATA_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(ADDR_WIDTH)
    ) memory (
        .wclk(wclk),
        .wen(winc & ~wfull),
        .waddr(waddr),
        .wdata(wdata),
        .rclk(rclk),
        .raddr(raddr),
        .rdata(rdata)
    );
    
    // sync read pointer to write clock domain
    sync_2ff #(.WIDTH(ADDR_WIDTH+1)) sync_r2w (
        .clk(wclk),
        .rst_n(wrst_n),
        .data_in(rptr_gray),
        .data_out(rptr_gray_sync)
    );
    
    // sync write pointer to read clock domain
    sync_2ff #(.WIDTH(ADDR_WIDTH+1)) sync_w2r (
        .clk(rclk),
        .rst_n(rrst_n),
        .data_in(wptr_gray),
        .data_out(wptr_gray_sync)
    );
    
    // write pointer and full flag logic
    wptr_full #(.ADDR_WIDTH(ADDR_WIDTH)) write_ctrl (
        .wclk(wclk),
        .wrst_n(wrst_n),
        .winc(winc),
        .rptr_gray_sync(rptr_gray_sync),
        .waddr(waddr),
        .wptr_gray(wptr_gray),
        .wfull(wfull)
    );
    
    // read pointer and empty flag logic
    rptr_empty #(.ADDR_WIDTH(ADDR_WIDTH)) read_ctrl (
        .rclk(rclk),
        .rrst_n(rrst_n),
        .rinc(rinc),
        .wptr_gray_sync(wptr_gray_sync),
        .raddr(raddr),
        .rptr_gray(rptr_gray),
        .rempty(rempty)
    );

endmodule
