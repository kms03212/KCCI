`timescale 1ns / 1ps

module axi_spi_peripheral #(
    parameter integer C_S_AXI_DATA_WIDTH = 32,
    parameter integer C_S_AXI_ADDR_WIDTH = 4
) (
    output logic spi_sclk,
    output logic spi_mosi,
    input  logic spi_miso,
    output logic spi_ss_n,

    input  logic                              s_axi_aclk,
    input  logic                              s_axi_aresetn,
    input  logic [C_S_AXI_ADDR_WIDTH-1:0]     s_axi_awaddr,
    input  logic [2:0]                        s_axi_awprot,
    input  logic                              s_axi_awvalid,
    output logic                              s_axi_awready,
    input  logic [C_S_AXI_DATA_WIDTH-1:0]     s_axi_wdata,
    input  logic [(C_S_AXI_DATA_WIDTH/8)-1:0] s_axi_wstrb,
    input  logic                              s_axi_wvalid,
    output logic                              s_axi_wready,
    output logic [1:0]                        s_axi_bresp,
    output logic                              s_axi_bvalid,
    input  logic                              s_axi_bready,
    input  logic [C_S_AXI_ADDR_WIDTH-1:0]     s_axi_araddr,
    input  logic [2:0]                        s_axi_arprot,
    input  logic                              s_axi_arvalid,
    output logic                              s_axi_arready,
    output logic [C_S_AXI_DATA_WIDTH-1:0]     s_axi_rdata,
    output logic [1:0]                        s_axi_rresp,
    output logic                              s_axi_rvalid,
    input  logic                              s_axi_rready
);
    // Register map
    // 0x00 CR  : read [1]=done, [0]=busy / write [1]=clear done, [0]=start
    // 0x04 TDR : transmit data [7:0]
    // 0x08 RDR : received data [7:0]
    // 0x0C BRR : SCLK divider [7:0]
    logic [7:0] tdr;
    logic [7:0] rdr;
    logic [7:0] brr;
    logic       done_flag;

    logic [C_S_AXI_ADDR_WIDTH-1:0] awaddr_hold;
    logic [C_S_AXI_DATA_WIDTH-1:0] wdata_hold;
    logic [(C_S_AXI_DATA_WIDTH/8)-1:0] wstrb_hold;
    logic aw_hold_valid, w_hold_valid;

    wire aw_accept = s_axi_awvalid && s_axi_awready;
    wire w_accept  = s_axi_wvalid  && s_axi_wready;
    wire write_fire = !s_axi_bvalid &&
                      (aw_hold_valid || aw_accept) &&
                      (w_hold_valid  || w_accept);

    wire [C_S_AXI_ADDR_WIDTH-1:0] write_addr =
        aw_hold_valid ? awaddr_hold : s_axi_awaddr;
    wire [C_S_AXI_DATA_WIDTH-1:0] write_data =
        w_hold_valid ? wdata_hold : s_axi_wdata;
    wire [(C_S_AXI_DATA_WIDTH/8)-1:0] write_strb =
        w_hold_valid ? wstrb_hold : s_axi_wstrb;

    logic [7:0] spi_rx_data;
    logic spi_busy, spi_done, spi_start;

    assign s_axi_awready = !aw_hold_valid && !s_axi_bvalid;
    assign s_axi_wready  = !w_hold_valid  && !s_axi_bvalid;
    assign s_axi_bresp   = 2'b00;
    assign s_axi_arready = !s_axi_rvalid;
    assign s_axi_rresp   = 2'b00;

    // AXI write address/data buffering and response.
    always_ff @(posedge s_axi_aclk) begin
        if (!s_axi_aresetn) begin
            awaddr_hold  <= '0;
            wdata_hold   <= '0;
            wstrb_hold   <= '0;
            aw_hold_valid <= 1'b0;
            w_hold_valid  <= 1'b0;
            s_axi_bvalid  <= 1'b0;
        end else begin
            if (aw_accept) begin
                awaddr_hold  <= s_axi_awaddr;
                aw_hold_valid <= 1'b1;
            end
            if (w_accept) begin
                wdata_hold  <= s_axi_wdata;
                wstrb_hold  <= s_axi_wstrb;
                w_hold_valid <= 1'b1;
            end

            if (write_fire) begin
                aw_hold_valid <= 1'b0;
                w_hold_valid  <= 1'b0;
                s_axi_bvalid  <= 1'b1;
            end else if (s_axi_bvalid && s_axi_bready) begin
                s_axi_bvalid <= 1'b0;
            end
        end
    end

    // SPI registers and write side effects.
    always_ff @(posedge s_axi_aclk) begin
        if (!s_axi_aresetn) begin
            tdr       <= 8'h00;
            rdr       <= 8'h00;
            brr       <= 8'd49;
            done_flag <= 1'b0;
            spi_start <= 1'b0;
        end else begin
            spi_start <= 1'b0;

            if (spi_done) begin
                rdr       <= spi_rx_data;
                done_flag <= 1'b1;
            end

            if (write_fire && write_strb[0]) begin
                case (write_addr[3:2])
                    2'd0: begin
                        if (write_data[1])
                            done_flag <= 1'b0;
                        if (write_data[0] && !spi_busy) begin
                            spi_start <= 1'b1;
                            done_flag <= 1'b0;
                        end
                    end
                    2'd1: tdr <= write_data[7:0];
                    2'd3: brr <= write_data[7:0];
                    default: ;
                endcase
            end
        end
    end

    // AXI read channel.
    always_ff @(posedge s_axi_aclk) begin
        if (!s_axi_aresetn) begin
            s_axi_rdata  <= '0;
            s_axi_rvalid <= 1'b0;
        end else begin
            if (s_axi_arvalid && s_axi_arready) begin
                case (s_axi_araddr[3:2])
                    2'd0: s_axi_rdata <= {{(C_S_AXI_DATA_WIDTH-2){1'b0}},
                                           done_flag, spi_busy};
                    2'd1: s_axi_rdata <= {{(C_S_AXI_DATA_WIDTH-8){1'b0}}, tdr};
                    2'd2: s_axi_rdata <= {{(C_S_AXI_DATA_WIDTH-8){1'b0}}, rdr};
                    2'd3: s_axi_rdata <= {{(C_S_AXI_DATA_WIDTH-8){1'b0}}, brr};
                    default: s_axi_rdata <= '0;
                endcase
                s_axi_rvalid <= 1'b1;
            end else if (s_axi_rvalid && s_axi_rready) begin
                s_axi_rvalid <= 1'b0;
            end
        end
    end

    spi_master u_spi_master (
        .clk     (s_axi_aclk),
        .rst_n   (s_axi_aresetn),
        .clk_div (brr),
        .start   (spi_start),
        .tx_data (tdr),
        .rx_data (spi_rx_data),
        .busy    (spi_busy),
        .done    (spi_done),
        .sclk    (spi_sclk),
        .mosi    (spi_mosi),
        .miso    (spi_miso),
        .ss_n    (spi_ss_n)
    );

    // Protection attributes are unused by this simple peripheral.
    wire unused_prot = ^s_axi_awprot ^ ^s_axi_arprot;

endmodule

