module fifo_mem #(
    parameter DATA_WIDTH = 8,
    parameter ADDR_WIDTH = 4
)(
    input  logic                  wclk,
    input  logic                  wen,
    input  logic [ADDR_WIDTH-1:0] waddr,
    input  logic [DATA_WIDTH-1:0] wdata,
    
    input  logic                  rclk,
    input  logic [ADDR_WIDTH-1:0] raddr,
    output logic [DATA_WIDTH-1:0] rdata
);

    // memory array: 2^ADDR_WIDTH locations of DATA_WIDTH bits
    logic [DATA_WIDTH-1:0] mem [0:(1<<ADDR_WIDTH)-1];
    
    // write operation - synchronous to wclk
    always_ff @(posedge wclk) begin
        if (wen)
            mem[waddr] <= wdata;
    end
    
    // read operation - synchronous to rclk
    always_ff @(posedge rclk) begin
        rdata <= mem[raddr];
    end

endmodule
