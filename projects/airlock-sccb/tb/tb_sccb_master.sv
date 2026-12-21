`timescale 1ns / 1ps

module tb_sccb_master;

    logic       clk;
    logic       reset;
    logic       start;
    logic [7:0] reg_addr;
    logic [7:0] reg_data;
    logic       scl;
    tri         sda;
    logic       busy;
    logic       done;

    logic [7:0] received_byte [0:2];
    integer     start_count;
    integer     stop_count;
    integer     byte_index;
    integer     bit_index;
    time        scl_rise_time;
    time        scl_period;

    pullup (sda);

    sccb_master dut (
        .clk     (clk),
        .reset   (reset),
        .start   (start),
        .reg_addr(reg_addr),
        .reg_data(reg_data),
        .scl     (scl),
        .sda     (sda),
        .busy    (busy),
        .done    (done)
    );

    always #5 clk = ~clk;

    always @(negedge sda) begin
        if (busy && scl) start_count = start_count + 1;
    end

    always @(posedge sda) begin
        if (busy && scl) stop_count = stop_count + 1;
    end

    initial begin
        clk         = 1'b0;
        reset       = 1'b1;
        start       = 1'b0;
        reg_addr    = 8'h12;
        reg_data    = 8'h80;
        start_count = 0;
        stop_count  = 0;

        #100;
        reset = 1'b0;

        @(posedge clk);
        start = 1'b1;
        wait (busy == 1'b1);
        @(posedge clk);
        start = 1'b0;

        for (byte_index = 0; byte_index < 3; byte_index = byte_index + 1) begin
            for (bit_index = 7; bit_index >= 0; bit_index = bit_index - 1) begin
                @(posedge scl);
                received_byte[byte_index][bit_index] = sda;

                if ((byte_index == 0) && (bit_index == 7)) begin
                    scl_rise_time = $time;
                end
                if ((byte_index == 0) && (bit_index == 6)) begin
                    scl_period = $time - scl_rise_time;
                end
            end
            @(posedge scl);
        end

        wait (done == 1'b1);
        #20;

        if (received_byte[0] !== 8'h42) begin
            $error("DEVICE address mismatch: %02h", received_byte[0]);
        end
        if (received_byte[1] !== 8'h12) begin
            $error("REGISTER address mismatch: %02h", received_byte[1]);
        end
        if (received_byte[2] !== 8'h80) begin
            $error("REGISTER data mismatch: %02h", received_byte[2]);
        end
        if (scl_period != 10000ns) begin
            $error("SCL period mismatch: %0t", scl_period);
        end
        if (start_count != 1) begin
            $error("START count mismatch: %0d", start_count);
        end
        if (stop_count != 1) begin
            $error("STOP count mismatch: %0d", stop_count);
        end
        if (busy !== 1'b0) begin
            $error("busy did not return low");
        end

        if ((received_byte[0] === 8'h42) &&
            (received_byte[1] === 8'h12) &&
            (received_byte[2] === 8'h80) &&
            (scl_period == 10000ns) &&
            (start_count == 1) &&
            (stop_count == 1) &&
            (busy === 1'b0)) begin
            $display("SCCB TEST PASSED");
        end

        $finish;
    end

    initial begin
        #500000;
        $fatal(1, "Simulation timeout");
    end

endmodule
