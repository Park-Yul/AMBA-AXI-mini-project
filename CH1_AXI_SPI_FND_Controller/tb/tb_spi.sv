`timescale 1ns / 1ps

module tb_spi;

    // spi_v1_0
    logic       s00_axi_aclk;  // clock domain of spi master
    logic       s00_axi_aresetn;
    // AW Channel
    logic       [3:0] s00_axi_awaddr;
    logic       [2:0] s00_axi_awprot;
    logic       s00_axi_awvalid;
    logic       s00_axi_awready;
    // W Channel
    logic       [31:0] s00_axi_wdata;
    logic       [3:0]s00_axi_wstrb;
    logic       s00_axi_wvalid;
    logic       s00_axi_wready;
    // B Channel
    logic       [1:0]s00_axi_bresp;
    logic       s00_axi_bvalid;
    logic       s00_axi_bready;
    /// AR Channel
    logic       [3:0] s00_axi_araddr;
    logic       [2:0]s00_axi_arprot;
    logic       s00_axi_arvalid;
    logic       s00_axi_arready;
    // R Channel
    logic       [31:0] s00_axi_rdata;
    logic       [1:0]s00_axi_rresp;
    logic       s00_axi_rvalid;
    logic       s00_axi_rready;

    // spi_slave_wrapper
    logic       i_clk;  // clock domain of spi slave
    logic       i_rst_n;
    logic [3:0] o_fnd_com;
    logic [7:0] o_fnd_data;

    // wire
    logic       w_sclk;
    logic       w_mosi;
    logic       w_miso;
    logic       w_ss_n;

    // spi_v1_0 instantiation
    spi_v1_0 spi_v1_0_dut (
        .*,
        .o_sclk(w_sclk),
        .o_mosi(w_mosi),
        .i_miso(w_miso),
        .o_ss_n(w_ss_n)
    );

    // spi_slave_wrapper instantiation
    spi_slave_wrapper spi_slave_wrapper_dut (
        .*,
        .i_sclk(w_sclk),
        .i_mosi(w_mosi),
        .o_miso(w_miso),
        .i_ss_n(w_ss_n)
    );

    // task for write data
    task axi_spi_write(logic [31:0] addr, logic [31:0] data);
        @(posedge s00_axi_aclk) #1;
        // AW
        s00_axi_awaddr  <= addr;
        s00_axi_awvalid <= 1'b1;
        // W
        s00_axi_wdata   <= data;
        s00_axi_wvalid  <= 1'b1;
        // B
        s00_axi_bready  <= 1'b1;
        wait (s00_axi_awready && s00_axi_wready);
        @(posedge s00_axi_aclk) #1;
        s00_axi_awvalid <= 1'b0;
        s00_axi_wvalid  <= 1'b0;
        wait (s00_axi_bvalid);
        @(posedge s00_axi_aclk) #1;
        s00_axi_bready <= 1'b0;
        $display("[%t] WRITE AWADDR = 0x%0h, WDATA = 0x%0h", $time, addr, data);
    endtask

    // spi master clock generation
    initial begin
        s00_axi_aclk = 1'b0;
        forever #5 s00_axi_aclk = ~s00_axi_aclk;
    end

    // spi slave clock generation
    initial begin
        i_clk = 1'b0;
        #2;
        forever #5 i_clk = ~i_clk;
    end

    // scenario
    initial begin
        s00_axi_aresetn = 1'b0;
        i_rst_n = 1'b0;
        repeat (5) @(posedge s00_axi_aclk);
        #1 s00_axi_aresetn = 1'b1;
        @(posedge i_clk) #1;
        i_rst_n = 1'b1;

        repeat (2) @(posedge s00_axi_aclk);
        #1;
        axi_spi_write(32'h0C, 32'h04);
        # 10_000_000;
        axi_spi_write(32'h04, 32'hAA);
        # 10_000_000;
        axi_spi_write(32'h04, 32'h55);
        # 10_000_000;
        axi_spi_write(32'h04, 32'h00);
        # 10_000_000;
        axi_spi_write(32'h04, 32'hFF);
        # 10_000_000;

        repeat (5) @(posedge s00_axi_aclk);
        $finish;
    end

endmodule
