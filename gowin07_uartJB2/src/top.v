/*
*
* este progrmaa transmite por UART un dato Ascii-0..9
*
*/

module uart_test(
	input                        clk,
	input                        rst_n,
	input                        uart_rx,
	output                       uart_tx,
    output reg                   LED   
);




//-------------------------------------------------------------------------------------------------
 reg [31:0]contador=0;

 reg flagStart;

 reg [7:0]letra = 8'd33;           //dato a transmitir

 always @(posedge clk)
   begin
      contador <= contador +1;
      if (contador == 27_000_000/5) 
          begin 
             letra <= letra +1;
             if (letra> 8'd56)
                letra <= 8'd48;
       
             contador  <= 0;
             LED  = ~LED;
             if (state == IDLE)  
                flagStart <= 1'b1;
          end  
      else
            flagStart <= 1'b0;  

   end
 //-------------------------------------------------------------------------------------------------





//---------------------------variables para la comunicación serie  ---------------------------------
parameter                        CLK_FRE  = 27;//Mhz
parameter                        UART_FRE = 115200;//Mhz
localparam                       IDLE =  0;
localparam                       SEND =  1;   //send 
reg[7:0]                         tx_data;
reg[7:0]                         tx_str;
reg                              tx_data_valid;
wire                             tx_data_ready;
reg[7:0]                         tx_cnt;
wire[7:0]                        rx_data;
wire                             rx_data_valid;
wire                             rx_data_ready;
reg[3:0]                         state;
//-------------------------------------------------------------------------------------------------

parameter 	ENG_NUM  = 6 + 2;                  //text_data (=6) + CR+CN
parameter 	DATA_NUM = ENG_NUM + 1;            //

assign rx_data_ready = 1'b0;//always can receive data,


wire [ DATA_NUM * 8 - 1:0] send_data= {"Ascii-",letra,16'h0d0a};   //copia en el buffer 'Ascii-0..9'
//-------------------------------------------------------------------------------------------------


// Copia los datos al buffer de salida de 8 en 8 bits (1 byte) -------------------------------------
always@(*)
	tx_str <= send_data[(DATA_NUM - 1 - tx_cnt) * 8 +: 8];


// MAQUINA DE ESTADOS PARA ENVIAR DATOS -----------------------------------------------------------
always@(posedge clk or negedge rst_n)

    begin
    if(rst_n == 1'b0)
        begin
            tx_data  <= 8'd0;
            state    <= IDLE;
            tx_cnt   <= 8'd0;
            tx_data_valid <= 1'b0;
        end
	else
	case(state)
		IDLE:
            if (flagStart)
                state <= SEND;     //cada vez que flagStart = 1 -> comienza la transmisión
		SEND:
		begin
			tx_data <= tx_str;
			if(tx_data_valid == 1'b1 && tx_data_ready == 1'b1 && tx_cnt < DATA_NUM - 1)//Send 12 bytes data
                begin
                    tx_cnt <= tx_cnt + 8'd1; //Send data counter
                end
			else if(tx_data_valid && tx_data_ready)//last byte sent is complete
                begin
                    tx_cnt        <= 8'd0;
                    tx_data_valid <= 1'b0;
                    state <= IDLE;
                end
			else if(~tx_data_valid)
				tx_data_valid <= 1'b1;
		end
		
        default:
			state <= IDLE;
	endcase
end
//-----------------------------------------------------------------------------------------



/*

// - instancia recibir

uart_rx#
(
	.CLK_FRE(CLK_FRE),
	.BAUD_RATE(UART_FRE)
) uart_rx_inst
(
	.clk                        (clk                      ),
	.rst_n                      (rst_n                    ),
	.rx_data                    (rx_data                  ),
	.rx_data_valid              (rx_data_valid            ),
	.rx_data_ready              (rx_data_ready            ),
	.rx_pin                     (uart_rx                  )
);
*/

// - instancia enviar
uart_tx#
(
	.CLK_FRE(CLK_FRE),
	.BAUD_RATE(UART_FRE)
) uart_tx_inst
(
	.clk                        (clk                      ),
	.rst_n                      (rst_n                    ),
	.tx_data                    (tx_data                  ),
	.tx_data_valid              (tx_data_valid            ),
	.tx_data_ready              (tx_data_ready            ),
	.tx_pin                     (uart_tx                  )
);

endmodule

