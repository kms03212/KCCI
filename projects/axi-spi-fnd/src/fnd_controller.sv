`timescale 1ns / 1ps

module fnd_controller #(
    parameter integer REFRESH_BITS = 16
) (
    input  logic       clk,
    input  logic       rst_n,
    input  logic [7:0] rx_data,
    input  logic       rx_done,
    output logic [3:0] an,
    output logic [6:0] seg,
    output logic       dp
);
    logic [7:0] display_data;
    logic [REFRESH_BITS-1:0] refresh_cnt;
    logic [1:0] digit_sel;
    logic [3:0] digit_value;

    // SPI 수신이 끝났을 때만 표시 데이터를 갱신한다.
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            display_data <= 8'h00;
        end else if (rx_done) begin
            display_data <= rx_data;
        end
    end

    // 네 자리를 빠르게 번갈아 켜기 위한 주사 카운터
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            refresh_cnt <= '0;
        end else begin
            refresh_cnt <= refresh_cnt + 1'b1;
        end
    end

    assign digit_sel = refresh_cnt[REFRESH_BITS-1 -: 2];
    assign dp = 1'b1;  // 소수점 OFF (Active-Low)

    // AN과 SEG는 Basys3 보드에서 Active-Low이다.
    always_comb begin
        case (digit_sel)
            2'd0: begin
                an          = 4'b1110;
                digit_value = display_data[3:0];
            end
            2'd1: begin
                an          = 4'b1101;
                digit_value = display_data[7:4];
            end
            2'd2: begin
                an          = 4'b1011;
                digit_value = 4'h0;
            end
            default: begin
                an          = 4'b0111;
                digit_value = 4'h0;
            end
        endcase
    end

    // seg[6:0] = {g, f, e, d, c, b, a}, Active-Low
    always_comb begin
        case (digit_value)
            4'h0: seg = 7'b1000000;
            4'h1: seg = 7'b1111001;
            4'h2: seg = 7'b0100100;
            4'h3: seg = 7'b0110000;
            4'h4: seg = 7'b0011001;
            4'h5: seg = 7'b0010010;
            4'h6: seg = 7'b0000010;
            4'h7: seg = 7'b1111000;
            4'h8: seg = 7'b0000000;
            4'h9: seg = 7'b0010000;
            4'hA: seg = 7'b0001000;
            4'hB: seg = 7'b0000011;
            4'hC: seg = 7'b1000110;
            4'hD: seg = 7'b0100001;
            4'hE: seg = 7'b0000110;
            default: seg = 7'b0001110;
        endcase
    end

endmodule

