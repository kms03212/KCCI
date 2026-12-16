`timescale 1ns / 1ps

module spi_fnd_one_board_top (
    input  logic       clk,
    input  logic       reset,
    input  logic       btn_start,
    input  logic [7:0] sw,

    // SPI Master output pins
    output logic       spi_sclk_out,
    output logic       spi_mosi_out,
    output logic       spi_ss_n_out,

    // SPI Slave input pins: connect with three PMOD jumper wires
    input  logic       spi_sclk_in,
    input  logic       spi_mosi_in,
    input  logic       spi_ss_n_in,

    output logic [3:0] an,
    output logic [6:0] seg,
    output logic       dp,
    output logic       led_busy,
    output logic       led_done
);
    localparam logic [7:0] SPI_CLK_DIV = 8'd49; // 100 MHz -> 1 MHz SCLK

    logic rst_n;
    logic btn_meta, btn_sync, btn_d;
    logic start_pulse;
    logic [7:0] master_rx_data;
    logic master_busy, master_done;
    logic [7:0] slave_rx_data;
    logic slave_done;
    logic slave_miso_unused;
    logic [24:0] done_hold_cnt;

    assign rst_n       = ~reset;
    assign start_pulse = btn_sync & ~btn_d;
    assign led_busy    = master_busy;
    assign led_done    = |done_hold_cnt;

    // Convert the push button press into one system-clock pulse.
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            btn_meta <= 1'b0;
            btn_sync <= 1'b0;
            btn_d    <= 1'b0;
        end else begin
            btn_meta <= btn_start;
            btn_sync <= btn_meta;
            btn_d    <= btn_sync;
        end
    end

    // Hold the transfer-complete LED for about 0.25 seconds.
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            done_hold_cnt <= '0;
        end else if (master_done) begin
            done_hold_cnt <= 25'd25_000_000;
        end else if (done_hold_cnt != 0) begin
            done_hold_cnt <= done_hold_cnt - 1'b1;
        end
    end

    spi_master u_spi_master (
        .clk     (clk),
        .rst_n   (rst_n),
        .clk_div (SPI_CLK_DIV),
        .start   (start_pulse),
        .tx_data (sw),
        .rx_data (master_rx_data),
        .busy    (master_busy),
        .done    (master_done),
        .sclk    (spi_sclk_out),
        .mosi    (spi_mosi_out),
        .miso    (1'b0),
        .ss_n    (spi_ss_n_out)
    );

    spi_slave u_spi_slave (
        .clk     (clk),
        .rst_n   (rst_n),
        .sclk    (spi_sclk_in),
        .mosi    (spi_mosi_in),
        .ss_n    (spi_ss_n_in),
        .miso    (slave_miso_unused),
        .rx_data (slave_rx_data),
        .done    (slave_done)
    );

    fnd_controller u_fnd_controller (
        .clk     (clk),
        .rst_n   (rst_n),
        .rx_data (slave_rx_data),
        .rx_done (slave_done),
        .an      (an),
        .seg     (seg),
        .dp      (dp)
    );

endmodule

