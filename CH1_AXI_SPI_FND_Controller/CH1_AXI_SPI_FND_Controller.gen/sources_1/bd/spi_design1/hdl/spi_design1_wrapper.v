//Copyright 1986-2020 Xilinx, Inc. All Rights Reserved.
//--------------------------------------------------------------------------------
//Tool Version: Vivado v.2020.2 (win64) Build 3064766 Wed Nov 18 09:12:45 MST 2020
//Date        : Mon Nov 30 15:47:21 2026
//Host        : DESKTOP-7CFQ9ND running 64-bit major release  (build 9200)
//Command     : generate_target spi_design1_wrapper.bd
//Design      : spi_design1_wrapper
//Purpose     : IP block netlist
//--------------------------------------------------------------------------------
`timescale 1 ps / 1 ps

module spi_design1_wrapper
   (i_miso,
    i_mosi,
    i_sclk,
    i_ss_n,
    o_fnd_com,
    o_fnd_data,
    o_miso,
    o_mosi,
    o_sclk,
    o_ss_n,
    reset,
    sys_clock,
    usb_uart_rxd,
    usb_uart_txd);
  input i_miso;
  input i_mosi;
  input i_sclk;
  input i_ss_n;
  output [3:0]o_fnd_com;
  output [7:0]o_fnd_data;
  output o_miso;
  output o_mosi;
  output o_sclk;
  output o_ss_n;
  input reset;
  input sys_clock;
  input usb_uart_rxd;
  output usb_uart_txd;

  wire i_miso;
  wire i_mosi;
  wire i_sclk;
  wire i_ss_n;
  wire [3:0]o_fnd_com;
  wire [7:0]o_fnd_data;
  wire o_miso;
  wire o_mosi;
  wire o_sclk;
  wire o_ss_n;
  wire reset;
  wire sys_clock;
  wire usb_uart_rxd;
  wire usb_uart_txd;

  spi_design1 spi_design1_i
       (.i_miso(i_miso),
        .i_mosi(i_mosi),
        .i_sclk(i_sclk),
        .i_ss_n(i_ss_n),
        .o_fnd_com(o_fnd_com),
        .o_fnd_data(o_fnd_data),
        .o_miso(o_miso),
        .o_mosi(o_mosi),
        .o_sclk(o_sclk),
        .o_ss_n(o_ss_n),
        .reset(reset),
        .sys_clock(sys_clock),
        .usb_uart_rxd(usb_uart_rxd),
        .usb_uart_txd(usb_uart_txd));
endmodule
