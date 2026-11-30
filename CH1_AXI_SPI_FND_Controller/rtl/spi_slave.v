`timescale 1ns / 1ps

// spi_wrapper
module spi_slave_wrapper (
    input   wire    i_clk,
    input   wire    i_rst_n,
    // spi external
    input   wire    i_sclk,
    input   wire    i_mosi,
    output  wire    o_miso,
    input   wire    i_ss_n,
    // fnd external
    output  wire    [3:0]   o_fnd_com,
    output  wire    [7:0]   o_fnd_data
);

    // wire, reg
    wire    [7:0] w_tx_data;
    wire    [7:0] w_rx_data;
    wire    w_done;
    wire    [7:0] w_fnd;


    // spi_slave instantiation
    spi_slave U_SPI_SLAVE (
        .i_clk    (i_clk),
        .i_rst_n  (i_rst_n),
        // interal signals
        .i_tx_data(w_tx_data),
        .o_rx_data(w_rx_data),
        .o_done   (w_done),
        // external ports
        .i_sclk   (i_sclk),
        .i_mosi   (i_mosi),
        .o_miso   (o_miso),
        .i_ss_n   (i_ss_n)
    );

    // fnd_register instantiation
    fnd_register U_FND_REGISTER (
        .i_clk    (i_clk),
        .i_rst_n  (i_rst_n),
        // spi slave signal
        .o_tx_data(w_tx_data),
        .i_rx_data(w_rx_data),
        .i_done   (w_done),
        // fnd
        .o_fnd    (w_fnd)
    );

    // fnd_controller instantiation
    fnd_controller U_FND_CONTROLLER (
        .clk     (i_clk),
        .i_rst_n (i_rst_n),
        .fnd_in  (w_fnd),
        .fnd_com (o_fnd_com),
        .fnd_data(o_fnd_data)
    );

endmodule

// spi_slave
module spi_slave (
    input  wire       i_clk,
    input  wire       i_rst_n,
    // internal signals
    input  wire [7:0] i_tx_data,
    output wire [7:0] o_rx_data,
    output wire       o_done,
    // external ports
    input  wire       i_sclk,
    input  wire       i_mosi,
    output wire       o_miso,
    input  wire       i_ss_n
);
    // localparam
    localparam IDLE = 2'b00, START = 2'b01, DATA = 2'b10, STOP = 2'b11;

    // wire,reg
    // edge detector
    wire w_sclk_edge_rise, w_sclk_edge_fall;
    // synchronizer
    reg r_sclk_z, r_sclk_zz;
    reg r_mosi_z, r_mosi_zz;
    reg r_ss_n_z, r_ss_n_zz;
    // FSM
    reg [1:0] r_state;
    reg r_done, r_miso;
    reg [7:0] r_tx_shift_reg, r_rx_shift_reg;
    reg [2:0] r_bit_cnt;
    reg [7:0] r_rx_data;

    // CL(assign)
    assign o_rx_data = r_rx_data;
    assign o_done = r_done;
    assign o_miso = r_miso;

    // CL(edge detector)
    assign w_sclk_edge_rise = r_sclk_z & (~r_sclk_zz);
    assign w_sclk_edge_fall = (~r_sclk_z) & r_sclk_zz;

    // SL(synchronizer)
    always @(posedge i_clk or negedge i_rst_n) begin
        if (!i_rst_n) begin
            r_sclk_z  <= 1'b0;
            r_sclk_zz <= 1'b0;
            r_mosi_z  <= 1'b1;
            r_mosi_zz <= 1'b1;
            r_ss_n_z  <= 1'b1;
            r_ss_n_zz <= 1'b1;
        end else begin
            r_sclk_z  <= i_sclk;
            r_sclk_zz <= r_sclk_z;
            r_mosi_z  <= i_mosi;
            r_mosi_zz <= r_mosi_z;
            r_ss_n_z  <= i_ss_n;
            r_ss_n_zz <= r_ss_n_z;
        end
    end

    // SL(FSM)
    always @(posedge i_clk or negedge i_rst_n) begin
        if (!i_rst_n) begin
            r_state        <= IDLE;
            r_done         <= 0;
            r_miso         <= 1'b1;
            r_tx_shift_reg <= 0;
            r_rx_shift_reg <= 0;
            r_bit_cnt      <= 0;
            r_rx_data      <= 0;
        end else begin

            case (r_state)
                IDLE: begin
                    r_done <= 1'b0;
                    r_miso <= 1'b1;
                    if (!r_ss_n_zz) begin
                        r_state <= START;
                        r_tx_shift_reg <= i_tx_data;
                        r_bit_cnt <= 0;
                    end
                end
                START: begin
                    r_state <= DATA;
                    r_miso <= r_tx_shift_reg[7];
                    r_tx_shift_reg <= {r_tx_shift_reg[6:0], 1'b0};
                end

                DATA: begin
                    if (w_sclk_edge_rise) begin
                        r_rx_shift_reg <= {r_rx_shift_reg[6:0], r_mosi_zz};
                    end else if (w_sclk_edge_fall) begin
                        if (r_bit_cnt < 7) begin
                            r_miso <= r_tx_shift_reg[7];
                            r_tx_shift_reg <= {r_tx_shift_reg[6:0], 1'b0};
                            r_bit_cnt <= r_bit_cnt + 1;
                        end else begin
                            r_state   <= STOP;
                            r_rx_data <= r_rx_shift_reg;
                        end
                    end
                end

                STOP: begin
                    r_state <= IDLE;
                    r_done  <= 1'b1;
                    r_miso  <= 1'b1;
                end

                default: begin
                    r_state <= IDLE;
                end
            endcase
        end
    end
endmodule

// fnd_register
module fnd_register (
    input   wire    i_clk,
    input   wire    i_rst_n,
    // spi slave signal
    output  wire    [7:0] o_tx_data,
    input   wire    [7:0] i_rx_data,
    input   wire    i_done,
    // fnd
    output  wire    [7:0] o_fnd
);

    // wire, reg
    reg [7:0] r_fnd_reg;

    // CL(assign)
    assign o_tx_data = r_fnd_reg;
    assign o_fnd = r_fnd_reg;

    // SL
    always @(posedge i_clk or negedge i_rst_n) begin
        if (!i_rst_n) begin
            r_fnd_reg <= 0;
        end else begin
            if (i_done) begin
                r_fnd_reg <= i_rx_data;
            end
        end
    end
endmodule
