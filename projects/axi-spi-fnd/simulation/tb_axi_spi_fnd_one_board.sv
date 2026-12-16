`timescale 1ns / 1ps

module tb_axi_spi_fnd_one_board;
    logic clk, resetn;
    logic [3:0] awaddr, araddr;
    logic [2:0] awprot, arprot;
    logic awvalid, awready;
    logic [31:0] wdata;
    logic [3:0] wstrb;
    logic wvalid, wready;
    logic [1:0] bresp;
    logic bvalid, bready;
    logic arvalid, arready;
    logic [31:0] rdata;
    logic [1:0] rresp;
    logic rvalid, rready;
    logic spi_sclk, spi_mosi, spi_miso, spi_ss_n;
    logic [7:0] slave_rx_data;
    logic slave_done, slave_miso;
    logic [3:0] an;
    logic [6:0] seg;
    logic dp;

    initial clk = 1'b0;
    always #5 clk = ~clk;

    axi_spi_peripheral dut (
        .spi_sclk(spi_sclk), .spi_mosi(spi_mosi),
        .spi_miso(spi_miso), .spi_ss_n(spi_ss_n),
        .s_axi_aclk(clk), .s_axi_aresetn(resetn),
        .s_axi_awaddr(awaddr), .s_axi_awprot(awprot),
        .s_axi_awvalid(awvalid), .s_axi_awready(awready),
        .s_axi_wdata(wdata), .s_axi_wstrb(wstrb),
        .s_axi_wvalid(wvalid), .s_axi_wready(wready),
        .s_axi_bresp(bresp), .s_axi_bvalid(bvalid), .s_axi_bready(bready),
        .s_axi_araddr(araddr), .s_axi_arprot(arprot),
        .s_axi_arvalid(arvalid), .s_axi_arready(arready),
        .s_axi_rdata(rdata), .s_axi_rresp(rresp),
        .s_axi_rvalid(rvalid), .s_axi_rready(rready)
    );

    // Physical loopback path: Master PMOD outputs -> jumper wires -> Slave inputs.
    spi_slave u_spi_slave (
        .clk(clk), .rst_n(resetn), .sclk(spi_sclk), .mosi(spi_mosi),
        .ss_n(spi_ss_n), .miso(slave_miso),
        .rx_data(slave_rx_data), .done(slave_done)
    );
    assign spi_miso = 1'b0;

    fnd_controller #(.REFRESH_BITS(4)) u_fnd_controller (
        .clk(clk), .rst_n(resetn), .rx_data(slave_rx_data),
        .rx_done(slave_done), .an(an), .seg(seg), .dp(dp)
    );

    task automatic axi_write(input logic [3:0] addr,
                             input logic [31:0] data);
        begin
            @(negedge clk);
            awaddr  = addr;
            awvalid = 1'b1;
            wdata   = data;
            wstrb   = 4'b1111;
            wvalid  = 1'b1;
            bready  = 1'b1;

            do @(posedge clk); while (!(awready && wready));
            @(negedge clk);
            awvalid = 1'b0;
            wvalid  = 1'b0;

            wait (bvalid == 1'b1);
            @(negedge clk);
            bready = 1'b0;
        end
    endtask

    task automatic axi_read(input logic [3:0] addr,
                            output logic [31:0] data);
        begin
            @(negedge clk);
            araddr  = addr;
            arvalid = 1'b1;
            rready  = 1'b1;
            do @(posedge clk); while (!arready);
            @(negedge clk);
            arvalid = 1'b0;
            wait (rvalid == 1'b1);
            data = rdata;
            @(negedge clk);
            rready = 1'b0;
        end
    endtask

    task automatic send_and_check(input logic [7:0] data);
        logic [31:0] status;
        begin
            axi_write(4'h4, {24'h0, data}); // TDR
            axi_write(4'h0, 32'h1);         // CR.start
            @(posedge slave_done);
            #1;
            if (slave_rx_data !== data) begin
                $error("AXI-SPI receive mismatch: expected=%02h actual=%02h",
                       data, slave_rx_data);
                $fatal;
            end
            repeat (3) @(posedge clk);
            if (u_fnd_controller.display_data !== data) begin
                $error("FND mismatch: expected=%02h actual=%02h",
                       data, u_fnd_controller.display_data);
                $fatal;
            end
            wait (dut.spi_done == 1'b1);
            repeat (2) @(posedge clk);
            axi_read(4'h0, status);
            if (status[1] !== 1'b1) begin
                $error("CR.done was not set: CR=%08h", status);
                $fatal;
            end
        end
    endtask

    logic [31:0] readback;
    initial begin
        resetn  = 1'b0;
        awaddr  = '0; awprot = '0; awvalid = 1'b0;
        wdata   = '0; wstrb = '0; wvalid = 1'b0;
        bready  = 1'b0;
        araddr  = '0; arprot = '0; arvalid = 1'b0;
        rready  = 1'b0;

        repeat (5) @(posedge clk);
        resetn = 1'b1;
        repeat (3) @(posedge clk);

        axi_write(4'hC, 32'd4); // BRR: 10 MHz in simulation
        axi_read(4'hC, readback);
        if (readback[7:0] !== 8'd4) $fatal("BRR readback failed");

        send_and_check(8'h35);
        send_and_check(8'h78);

        $display("PASS: AXI register writes transmitted 35 and 78 to the FND path.");
       $finish;
    end

endmodule

