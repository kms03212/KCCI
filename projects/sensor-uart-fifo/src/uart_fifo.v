`timescale 1ns / 1ps

module uart_fifo (
    input        clk,
    input        reset,
    input        rx,
    input        rx_pop,
    input  [7:0] tx_data,
    input        tx_push,
    output       tx,
    output [7:0] rx_data,
    output       rx_empty,
    output       tx_full
);

    wire       w_baud_tick_x16;
    wire [7:0] w_rx_data;
    wire       w_rx_done;
    wire [7:0] w_fifo_rx_rdata;
    wire       w_fifo_rx_full;
    wire [7:0] w_fifo_tx_rdata;
    wire       w_fifo_tx_empty;
    wire       w_tx_busy;
    wire       w_tx_done;
    wire       w_tx_start;

    assign w_tx_start = ~w_fifo_tx_empty & ~w_tx_busy;
    assign rx_data = w_fifo_rx_rdata;

    // UART RX
    uart_rx U_UART_RX (
        .clk        (clk),
        .reset      (reset),
        .i_baud_tick(w_baud_tick_x16),
        .rx         (rx),
        .rx_done    (w_rx_done),
        .rx_data    (w_rx_data)
    );
    // RX FIFO
    fifo #(
        .WIDTH(2)
    ) U_FIFO_RX (
        .clk  (clk),
        .reset(reset),
        .push (w_rx_done),
        .pop  (rx_pop),
        .wdata(w_rx_data),
        .rdata(w_fifo_rx_rdata),
        .full (w_fifo_rx_full),
        .empty(rx_empty)
    );
    // TX FIFO
    fifo #(
        .WIDTH(2)
    ) U_FIFO_TX (
        .clk  (clk),
        .reset(reset),
        .push (tx_push),
        .pop  (w_tx_start),
        .wdata(tx_data),
        .rdata(w_fifo_tx_rdata),
        .full (tx_full),
        .empty(w_fifo_tx_empty)
    );
    // UART TX
    uart_tx U_UART_TX (
        .clk        (clk),
        .reset      (reset),
        .tx_start   (w_tx_start),
        .tx_data    (w_fifo_tx_rdata),
        .i_baud_tick(w_baud_tick_x16),
        .tx_busy    (w_tx_busy),
        .tx_done    (w_tx_done),
        .tx         (tx)
    );
    // Baud Tick
    baud_tick_x16 U_BAUD_TICK_X16 (
        .clk        (clk),
        .reset      (reset),
        .o_baud_tick(w_baud_tick_x16)
    );

endmodule
