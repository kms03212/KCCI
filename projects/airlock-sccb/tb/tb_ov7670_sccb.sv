`timescale 1ns / 1ps

module tb_ov7670_sccb;

    localparam integer CLK_FREQ_HZ  = 100_000_000;
    localparam integer SCCB_FREQ_HZ = 5_000_000;

    logic       clk;
    logic       reset;
    logic       scl;
    wire        sda;
    logic       cam_sda_low;
    logic       init_done;
    logic       ack_error;
    logic [6:0] init_index;

    integer scl_rise_count;
    integer tx_count;
    integer expected_index;

    assign sda = cam_sda_low ? 1'b0 : 1'bz;

    ov7670_sccb #(
        .CLK_FREQ_HZ    (CLK_FREQ_HZ),
        .SCCB_FREQ_HZ   (SCCB_FREQ_HZ),
        .PWR_WAIT_CYCLES(10),
        .RST_WAIT_CYCLES(10)
    ) dut (
        .clk       (clk),
        .reset     (reset),
        .scl       (scl),
        .sda       (sda),
        .init_done (init_done),
        .ack_error (ack_error),
        .init_index(init_index)
    );

    always #5 clk = ~clk;

    always @(negedge sda) begin
        if (scl === 1'b1) begin
            scl_rise_count = 0;
        end
    end

    always @(posedge scl) begin
        if (!reset) begin
            scl_rise_count = scl_rise_count + 1;
        end
    end

    always @(negedge scl) begin
        if ((scl_rise_count == 8) ||
            (scl_rise_count == 17) ||
            (scl_rise_count == 26)) begin
            cam_sda_low = 1'b1;
        end else begin
            cam_sda_low = 1'b0;
        end
    end

    always @(posedge dut.busy) begin
        if (init_index !== expected_index[6:0]) begin
            $fatal(1, "Index error: expected %0d, got %0d",
                   expected_index, init_index);
        end

        tx_count       = tx_count + 1;
        expected_index = expected_index + 1;
    end

    initial begin
        clk            = 1'b0;
        reset          = 1'b1;
        cam_sda_low    = 1'b0;
        scl_rise_count = 0;
        tx_count       = 0;
        expected_index = 0;

        #100;
        reset = 1'b0;

        wait (init_done === 1'b1);
        #100;

        if (tx_count != 77) begin
            $fatal(1, "Transaction count error: expected 77, got %0d", tx_count);
        end

        if (init_index != 7'd76) begin
            $fatal(1, "Final index error: expected 76, got %0d", init_index);
        end

        if (ack_error) begin
            $fatal(1, "ACK error detected");
        end

        $display("OV7670 SCCB initialization test passed");
        $finish;
    end

    initial begin
        #2_000_000;
        $fatal(1, "Simulation timeout");
    end

endmodule
