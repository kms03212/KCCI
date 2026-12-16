`timescale 1ns / 1ps

module tb_spi_master_slave;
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

    initial clk = 1'b0;
    always #5 clk = ~clk;

    spi_master u_spi_master (
        .clk     (clk),
        .rst_n   (rst_n),
        .clk_div (clk_div),
        .start   (start),
        .tx_data (tx_data),
        .rx_data (master_rx_data),
        .busy    (master_busy),
        .done    (master_done),
        .sclk    (sclk),
        .mosi    (mosi),
        .miso    (miso),
        .ss_n    (ss_n)
    );

    spi_slave u_spi_slave (
        .clk     (clk),
        .rst_n   (rst_n),
        .sclk    (sclk),
        .mosi    (mosi),
        .ss_n    (ss_n),
        .miso    (miso),
        .rx_data (slave_rx_data),
        .done    (slave_done)
    );

    task automatic spi_send_and_check(input logic [7:0] data);
        begin
            @(negedge clk);
            tx_data = data;
            start   = 1'b1;
            @(negedge clk);
            start   = 1'b0;

            @(posedge slave_done);
            #1;
            if (slave_rx_data !== data) begin
                $error("SPI receive mismatch: expected=%02h, actual=%02h",
                       data, slave_rx_data);
                $fatal;
            end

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

        spi_send_and_check(8'hAA);
        spi_send_and_check(8'h35);
        spi_send_and_check(8'hF0);

        $display("PASS: SPI Master-Slave received AA, 35, F0 correctly.");
        repeat (5) @(posedge clk);
        $finish;
    end

endmodule

