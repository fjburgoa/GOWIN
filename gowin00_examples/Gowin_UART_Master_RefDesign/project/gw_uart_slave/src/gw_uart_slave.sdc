//Copyright (C)2014-2021 GOWIN Semiconductor Corporation.
//All rights reserved.
//File Title: Timing Constraints file
//GOWIN Version: 1.9.8.01 
//Created Time: 2021-09-17 10:13:03
create_clock -name clkin -period 20 -waveform {0 10} [get_ports {SCLK}]
