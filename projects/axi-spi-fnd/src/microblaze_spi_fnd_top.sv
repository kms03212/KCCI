`timescale 1ns / 1ps

// Single-board demonstration top.
// MicroBlaze controls the AXI SPI master in the block design.  The SPI wires
// are looped back internally to the slave and the received byte is displayed
// on the Basys3 four-digit seven-segment display.
module microblaze_spi_fnd_top (
    input  logic       clk,
    input  logic       reset,
    output logic [3:0] an,
    output logic [6:0] seg,
    output logic       dp
);
    logic rst_n;
    logic spi_sclk;
    logic spi_mosi;
    logic spi_miso;
    logic spi_ss_n;
    logic [7:0] slave_rx_data;
    logic slave_done;

    assign rst_n = ~reset;

    microblaze_spi_system u_microblaze_system (
        .sys_clock  (clk),
        .reset      (reset),
        .spi_sclk_0 (spi_sclk),
        .spi_mosi_0 (spi_mosi),
        .spi_miso_0 (spi_miso),
        .spi_ss_n_0 (spi_ss_n)
    );

    spi_slave u_spi_slave (
        .clk     (clk),
        .rst_n   (rst_n),
        .sclk    (spi_sclk),
        .mosi    (spi_mosi),
        .ss_n    (spi_ss_n),
        .miso    (spi_miso),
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

