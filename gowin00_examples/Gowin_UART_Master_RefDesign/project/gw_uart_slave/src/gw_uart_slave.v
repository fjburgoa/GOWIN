`include "uart_slave_defines.vh"

module gw_uart_slave (
 SCLK,
 RSTN,
 RXD,
 TXD,
 receive_flag
);

 input  SCLK;
 input  RSTN;
 input  RXD;
 output TXD;
 output receive_flag;

uart_slave u_uart_slave(
 .sclk(SCLK),
 .rst_n(RSTN),
 .txd(TXD),
 .rxd(RXD),
 .receive_flag(receive_flag)
);

endmodule
