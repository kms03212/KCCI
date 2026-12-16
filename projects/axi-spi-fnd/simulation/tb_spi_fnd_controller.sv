`timescale 1ns / 1ps

module tb_spi_fnd_controller;
    logic       clk;
    logic       rst_n;
    logic [7:0] clk_div;
    logic       start;
    logic [7:0] tx_data;
    logic [7:0] master_rx_data;
    logic       master_busy;
    logic       master_done;
    logic       sclk;
    logic       mosi;
    logic       miso;
    logic       ss_n;
    logic [7:0] slave_rx_data;
    logic       slave_done;
    logic [3:0] an;
    logic [6:0] seg;
    logic       dp;

    initial clk = 1'b0;
    always #5 clk = ~clk;

    spi_master u_spi_master (
        .clk(clk), .rst_n(rst_n), .clk_div(clk_div), .start(start),
        .tx_data(tx_data), .rx_data(master_rx_data), .busy(master_busy),
        .done(master_done), .sclk(sclk), .mosi(mosi), .miso(miso), .ss_n(ss_n)
    );

    spi_slave u_spi_slave (
        .clk(clk), .rst_n(rst_n), .sclk(sclk), .mosi(mosi), .ss_n(ss_n),
        .miso(miso), .rx_data(slave_rx_data), .done(slave_done)
    );

    // 시뮬레이션 시간을 줄이기 위해 주사 카운터 폭을 4비트로 축소한다.
    fnd_controller #(.REFRESH_BITS(4)) u_fnd_controller (
        .clk(clk), .rst_n(rst_n), .rx_data(slave_rx_data),
        .rx_done(slave_done), .an(an), .seg(seg), .dp(dp)
    );

    task automatic send_byte(input logic [7:0] data);
        begin
            @(negedge clk);
            tx_data = data;
            start   = 1'b1;
            @(negedge clk);
            start   = 1'b0;
            wait (master_done == 1'b1);
            @(posedge clk);
        end
    endtask

    initial begin
        rst_n   = 1'b0;
        clk_div = 8'd4;
        start   = 1'b0;
        tx_data = 8'h00;

        repeat (5) @(posedge clk);
        rst_n = 1'b1;
        repeat (3) @(posedge clk);

        send_byte(8'h35);
        repeat (20) @(posedge clk);

        if (u_fnd_controller.display_data !== 8'h35) begin
            $error("FND data mismatch: expected=35, actual=%02h",
                   u_fnd_controller.display_data);
            $fatal;
        end

        $display("PASS: SPI data 35 is stored for FND display 0035.");
        $finish;
    end

endmodule

