//Copyright (C)2014-2021 GOWIN Semiconductor Corporation.
//All rights reserved.
//File Title: Timing Constraints file
//GOWIN Version: 1.9.8.01 
//Created Time: 2021-10-13 11:31:17
create_clock -name tck_pad_i -period 50 -waveform {0 25} [get_ports {tck_pad_i}]
create_clock -name clk_in -period 20 -waveform {0 10} [get_ports {clk_50M}]
create_generated_clock -name clk_sys -source [get_ports {clk_50M}] -master_clock clk_in -divide_by 1 -multiply_by 1 [get_nets {clk_sys}]
create_generated_clock -name rxclk -source [get_nets {clk_sys}] -master_clock clk_sys -divide_by 1 -multiply_by 1 [get_nets {u_UART_MASTER_Top/i4/rxclk_Z}]
set_clock_groups -asynchronous -group [get_clocks {clk_in}] -group [get_clocks {clk_sys}] -group [get_clocks {tck_pad_i}] -group [get_clocks {rxclk}]

