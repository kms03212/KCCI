`timescale 1ns / 1ps

module tb_spi_fnd_one_board;
    logic       clk;
    logic       reset;
    logic       btn_start;
    logic [7:0] sw;
    logic       spi_sclk_out;
    logic       spi_mosi_out;
    logic       spi_ss_n_out;
    logic       spi_sclk_in;
    logic       spi_mosi_in;
    logic       spi_ss_n_in;
    logic [3:0] an;
    logic [6:0] seg;
    logic       dp;
    logic       led_busy;
    logic       led_done;

    initial clk = 1'b0;
    always #5 clk = ~clk;

    // These assignments model the three physical PMOD jumper wires.
    assign spi_sclk_in = spi_sclk_out;
    assign spi_mosi_in = spi_mosi_out;
    assign spi_ss_n_in = spi_ss_n_out;

    spi_fnd_one_board_top dut (.*);

    task automatic press_start_and_check(input logic [7:0] data);
        begin
            sw = data;
            repeat (2) @(posedge clk);
            btn_start = 1'b1;
            repeat (4) @(posedge clk);
            btn_start = 1'b0;

            @(posedge dut.slave_done);
            #1;
            if (dut.slave_rx_data !== data) begin
                $error("Slave receive mismatch: expected=%02h, actual=%02h",
                       data, dut.slave_rx_data);
                $fatal;
            end

            repeat (3) @(posedge clk);
            if (dut.u_fnd_controller.display_data !== data) begin
                $error("FND data mismatch: expected=%02h, actual=%02h",
                       data, dut.u_fnd_controller.display_data);
                $fatal;
            end

            wait (dut.master_done == 1'b1);
            repeat (3) @(posedge clk);
        end
    endtask

    initial begin
        reset     = 1'b1;
        btn_start = 1'b0;
        sw        = 8'h00;

        repeat (5) @(posedge clk);
        reset = 1'b0;
        repeat (5) @(posedge clk);

        press_start_and_check(8'h35);
        press_start_and_check(8'h78);

        $display("PASS: one-board external SPI loopback received 35 and 78.");
        $finish;
    end

endmodule

