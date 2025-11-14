module async_fifo_tb;

    parameter DATA_WIDTH = 8;
    parameter ADDR_WIDTH = 4;
    parameter FIFO_DEPTH = (1 << ADDR_WIDTH);
    
    parameter WCLK_PERIOD = 10ns;  // 100 MHz
    parameter RCLK_PERIOD = 13ns;  // ~77 MHz
    
    // Signals
    logic wclk, rclk;
    logic wrst_n, rrst_n;
    logic winc, rinc;
    logic [DATA_WIDTH-1:0] wdata, rdata;
    logic wfull, rempty;
    
    async_fifo #(
        .DATA_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(ADDR_WIDTH)
    ) dut (.*);
    
    // glock gen
    initial begin
        wclk = 0;
        forever #(WCLK_PERIOD/2) wclk = ~wclk;
    end
    
    initial begin
        rclk = 0;
        forever #(RCLK_PERIOD/2) rclk = ~rclk;
    end
    
    // stimulus
    initial begin
        wrst_n = 0;
        rrst_n = 0;
        winc = 0;
        rinc = 0;
        wdata = 0;
        
        #(WCLK_PERIOD * 5);
        @(posedge wclk) wrst_n = 1;
        @(posedge rclk) rrst_n = 1;
        
        // 1. write until full
        $display("Test 1: Fill FIFO");
        repeat(FIFO_DEPTH + 2) begin
            @(posedge wclk);
            if (!wfull) begin
                winc <= 1;
                wdata <= wdata + 1;
            end else begin
                winc <= 0;
                $display("  FIFO full detected at count = %0d", wdata);
            end
        end
        winc <= 0;
        
        // 2. read until empty
        $display("Test 2: Empty FIFO");
        #(RCLK_PERIOD * 5);
        repeat(FIFO_DEPTH + 2) begin
            @(posedge rclk);
            if (!rempty) begin
                rinc <= 1;
                @(posedge rclk);
                $display("  Read data = %0d", rdata);
            end else begin
                rinc <= 0;
                $display("  FIFO empty detected");
            end
        end
        rinc <= 0;
        
        // 3. continuous write and read
        $display("Test 3: Simultaneous write/read");
        fork
            // writer process
            begin
                repeat(50) begin
                    @(posedge wclk);
                    if (!wfull) begin
                        winc <= 1;
                        wdata <= $random;
                    end else begin
                        winc <= 0;
                    end
                end
            end
            
            // reader process
            begin
                #(RCLK_PERIOD * 10); // start reading after some writes
                repeat(50) begin
                    @(posedge rclk);
                    if (!rempty) begin
                        rinc <= 1;
                    end else begin
                        rinc <= 0;
                    end
                end
            end
        join
        
        $display("All tests completed");
        $finish;
    end
    
    // monitor for debugging
    initial begin
        $monitor("Time=%0t wdata=%h wfull=%b rdata=%h rempty=%b", 
                 $time, wdata, wfull, rdata, rempty);
    end

endmodule
