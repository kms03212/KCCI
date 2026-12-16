`timescale 1ns / 1ps

module spi_slave (
    input  logic       clk,
    input  logic       rst_n,
    input  logic       sclk,
    input  logic       mosi,
    input  logic       ss_n,
    output logic       miso,
    output logic [7:0] rx_data,
    output logic       done
);
    logic sclk_meta, sclk_sync, sclk_d;
    logic mosi_meta, mosi_sync;
    logic ss_meta, ss_sync;
    logic [7:0] rx_shift_reg;
    logic [2:0] bit_cnt;

    wire sclk_rise = sclk_sync & ~sclk_d;

    assign miso = 1'b0;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            sclk_meta <= 1'b0;
            sclk_sync <= 1'b0;
            sclk_d    <= 1'b0;
            mosi_meta <= 1'b0;
            mosi_sync <= 1'b0;
            ss_meta   <= 1'b1;
            ss_sync   <= 1'b1;
        end else begin
            sclk_meta <= sclk;
            sclk_sync <= sclk_meta;
            sclk_d    <= sclk_sync;
            mosi_meta <= mosi;
            mosi_sync <= mosi_meta;
            ss_meta   <= ss_n;
            ss_sync   <= ss_meta;
        end
    end

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            rx_shift_reg <= 8'h00;
            rx_data      <= 8'h00;
            bit_cnt      <= 3'd0;
            done         <= 1'b0;
        end else begin
            done <= 1'b0;

            if (ss_sync) begin
                bit_cnt <= 3'd0;
            end else if (sclk_rise) begin
                rx_shift_reg <= {rx_shift_reg[6:0], mosi_sync};

                if (bit_cnt == 3'd7) begin
                    rx_data <= {rx_shift_reg[6:0], mosi_sync};
                    bit_cnt <= 3'd0;
                    done    <= 1'b1;
                end else begin
                    bit_cnt <= bit_cnt + 1'b1;
                end
            end
        end
    end


endmodule

