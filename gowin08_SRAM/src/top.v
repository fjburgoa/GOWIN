/*
*
* Este progrmaa transmite mete en memoria un dato cada 27MHz/10 cuando está en Modo 'W' y lo saca cuando está en modo 'R'
* usa una memoria circular de 256 bytes. Muestra por el terminal serie el dato guardado o leido.
*
*/

module uart_test(
	input                        clk,
	input                        rst_n,
    input                        read_mem,   
	input                        uart_rx,
	output                       uart_tx,
    
    output reg                   LED   
);

//-------------------------------------------------------------------------------------------------

//flanco de bajada pulsador S1 (izquierda)
 reg s_sync_0, s_sync_1;
 wire s_falling = s_sync_1 & ~s_sync_0;

 // Sincronización y detección de flanco
 always @(posedge clk) 
    begin
     s_sync_1 <= read_mem;
     s_sync_0 <= s_sync_1;  //<- aqui detecta que hay una pulsación cuando s_sync_0 = 1;
    end


//-------------------------------------------------------------------------------------------------
 reg [31:0]contador  = 0;
 
 reg flagStart;                     //saca por el Puerto Serie  
 reg rw_mode   = 1'b1;

 reg [7:0]letra  = 8'd33;           //dato a memorizar
 reg [7:0]header = "W";

 always @(posedge clk)
   begin
        
      //selección lectura-escritura con el pulsador S1
      if ((s_falling)&&(MEM_WRE==0))    //si se pulsa y estaba en lectura -> Escribe 
          begin 
            Mem_Addr     <= 0;          //resetea dirección de memoria
            MEM_WRE      <= 1;          //Write
            letra <= 8'd48;             //empieza en 0 
            contador     <= 26_999_999;
          end

      if ((s_falling)&&(MEM_WRE==1))    //si se pulsa y estaba en Escritura -> Lee
          begin  
            Mem_Addr     <= 0;
            MEM_WRE      <= 0;          //Read
            letra        <= 0;
            contador     <= 26_999_999;
          end

      //contador cíclico
      contador <= contador +1;
      if (contador == 27_000_000/10) 
          begin              
            contador  <= 0;
            LED  = ~LED;

            //Selecciona qué hacer si está en escritura o en lectura
            if (MEM_WRE)
                begin    
                    if ((Mem_Addr>=0)&&(Mem_Addr<9))            //los 10 primeros datos almacenados son -'s
                        letra <= "-";
                    else if ((Mem_Addr>245)&&(Mem_Addr<=255))   //los 10 últimos datos almacenados son +'s  
                        letra <= "+";
                    else
                        begin                                   //los datos entre medias son 0..9
                            letra <= letra +1;
                            if (letra> 8'd56)
                                letra <= 8'd48;
                            else if (letra < 8'd48)
                                letra <= 8'd48;
                        end    //fin if
                    
                    header       <= "W";
                    Mem_In       <= letra; 
                    Mem_Addr     <= Mem_Addr +1;
 
                end
            else
                begin
                    header       <= "R";
                    letra        <= Mem_Out;
                    Mem_Addr     <= Mem_Addr +1;     
                    Mem_In       <= 0;
                end
            
            if (state == IDLE)  
                flagStart <= 1'b1;
          end   
      else
          flagStart <= 1'b0;

   end


//---------------------------variables para la memoria --------------------------------------------

wire [7:0]                       Mem_Out;
reg [7:0]                        Mem_Addr = 8'd0;
reg [7:0]                        Mem_In   = 8'd0;
reg                              MEM_WRE  = 1'd1;

//---------------------------variables para la comunicación serie  ---------------------------------
parameter                        CLK_FRE  = 27;     //Mhz
parameter                        UART_FRE = 115200; //Mhz
localparam                       IDLE =  0;
localparam                       SEND =  1;         //send 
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

//parameter 	ENG_NUM  = 6;                  //text_data (=6) + CR+CN
parameter 	DATA_NUM =6;        //

assign rx_data_ready = 1'b0;//always can receive data,


wire [ DATA_NUM * 8 - 1:0] send_data= {".",header,letra,";",16'h0d0a};   //copia en el buffer '. + header + data + ;'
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
 

//-------------------------------------------------------------------------------------------------

// - instancia enviar -----------------------------------------------------------------------------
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


// - instancia memoria -----------------------------------------------------------------------------
Gowin_SP MyMem(
        .dout(Mem_Out), //output [7:0] dout
        .clk(clk), //input clk
        .oce(1'b1), //input oce
        .ce(1'b1), //input ce
        .reset(!rst_n), //input reset
        .wre(MEM_WRE), //input wre
        .ad(Mem_Addr), //input [7:0] ad
        .din(Mem_In) //input [7:0] din
    );


endmodule

