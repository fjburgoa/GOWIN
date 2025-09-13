module fsm_buttons (
    input wire clk,
    input wire rst,       // Reset síncrono activo alto
    input wire S1,        // Pulsador avance (activo a nivel bajo)
    input wire S2,        // Pulsador retroceso (activo a nivel bajo)
    output reg [3:0] led  // Un LED por estado
);

    // Codificación de estados
    parameter S0_state = 2'b00;
    parameter S1_state = 2'b01;
    parameter S2_state = 2'b10;
    parameter S3_state = 2'b11;
    
    reg [1:0] state, next_state;

    // Detectores de flanco de bajada
    reg s1_sync_0, s1_sync_1;
    reg s2_sync_0, s2_sync_1;

    wire s1_falling = s1_sync_1 & ~s1_sync_0;
    wire s2_falling = s2_sync_1 & ~s2_sync_0;

    // Sincronización y detección de flanco
    always @(posedge clk) begin
        s1_sync_1 <= S1;
        s1_sync_0 <= s1_sync_1;

        s2_sync_1 <= S2;
        s2_sync_0 <= s2_sync_1;
    end

    // Lógica de transición de estado
    always @(*) begin
        next_state = state;
        if (s1_falling) 
            case (state)
                S0_state: next_state = S1_state;
                S1_state: next_state = S2_state;
                S2_state: next_state = S3_state;
                S3_state: next_state = S0_state;
            endcase
        else if (s2_falling)
            case (state)
                S0_state: next_state = S3_state;
                S3_state: next_state = S2_state;
                S2_state: next_state = S1_state;
                S1_state: next_state = S0_state;
            endcase
    end

    // Registro de estado
    always @(posedge clk) begin
        if (!rst)
            state <= S0_state;
        else
            state <= next_state;
    end

    // Salida a LEDs
    always @(*) begin
        if (!rst) 
            led = 4'b0000; 
        else
            case (state)
                S0_state: led = ~4'b0001;
                S1_state: led = ~4'b0010;
                S2_state: led = ~4'b0100;
                S3_state: led = ~4'b1000;
                default: led = ~4'b0000;
            endcase
 
    end

endmodule


/*
module fsm_mealy (input wire S1, S2, clk, output wire [3:0]led);   //w = S2 (pin 3); rst = S1 (pin 4)
 
 reg y,Y;   
 reg z;

 parameter  A = 1'b0;
 parameter  B = 1'b1;
 
  always @(S1, y) begin
    case (y)
        A: if (!S1) 
             begin
                z = 0;
                Y = B;
             end
           else 
             begin
                z = 1;
                Y = A;
             end                
        B: if (!S1) 
             begin
                z = 1;
                Y = B;
             end
           else 
             begin
                z = 0;
                Y = A;
             end
    endcase
  end
            
  always @(negedge S2, posedge clk) begin
        if (!S2)
            y <= A;
        else
            y <= Y;

        

    end
 
  assign led[0] = ~z;  
  assign led[1] = 1;  
  assign led[2] = 1;  
  assign led[3] = 1;  

  
    

endmodule
*/


//////////////////////////////////////////////////////////////////////////////

/*
module fsm (input wire S1, S2, clk, output wire [3:0]led);

  reg [1:0] y, Y;

// Sincronización de entradas
    reg sS1, sS2;       // Primer registro de sincronización
    reg ssS1, ssS2;     // Segundo registro (evita metastabilidad)

    // Antibounce
    reg [15:0] cntS1 = 0, cntS2 = 0;
    reg rS1 = 0, rS2 = 0;
    localparam DEBOUNCE_MAX = 16'd15000;

  parameter [1:0] A = 2'b00;
  parameter [1:0] B = 2'b01;
  parameter [1:0] C = 2'b10;
  parameter [1:0] D = 2'b11;


    // Sincronización doble para evitar metastabilidad
    always @(posedge clk) begin
        sS1 <= S1;
        ssS1 <= sS1;
        sS2 <= S2;
        ssS2 <= sS2;
    end

    // Filtro antibounce S1
    always @(posedge clk) begin
        if (ssS1 == 1'b0) begin
            if (cntS1 < DEBOUNCE_MAX)
                cntS1 <= cntS1 + 1;
        end else begin
            cntS1 <= 0;
        end

        if (cntS1 == DEBOUNCE_MAX)
            rS1 <= 0;
        else
            rS1 <= 1;
    end

    // Filtro antibounce S2
    always @(posedge clk) begin
        if (ssS2 == 1'b0) begin
            if (cntS2 < DEBOUNCE_MAX)
                cntS2 <= cntS2 + 1;
        end else begin
            cntS2 <= 0;
        end

        if (cntS2 == DEBOUNCE_MAX)
            rS2 <= 0;
        else
            rS2 <= 1;
    end



 //combinacional

 always @(y, rS1,  rS2) begin
    case (y)
        A: if      (rS1)  Y <= B;
           else if (rS2)  Y <= D;
           //else           Y <= A; 

        B: if      (rS1)  Y <= C;
           else if (rS2)  Y <= A;
           //else           Y <= B;

        C: if      (rS1)  Y <= D;
           else if (rS2)  Y <= B;
           //else           Y <= C; 

        D: if      (rS1)  Y <= A;
           else if (rS2)  Y <= C;
           //else           Y <= D;

    endcase     
 end


 //secuencial
 always @(posedge clk) begin
    y <= Y;
 end
 
  assign led[0] = !(y==A);
  assign led[1] = !(y==B);
  assign led[2] = !(y==C);
  assign led[3] = !(y==D);
  
endmodule  


*/

//////////////////////////////////////////////////////////////////////////////


/*
module fsm (input wire w, rst, clk, output wire led);

  reg [1:0] y, Y;

  reg w_r;

 

  parameter [1:0] A = 2'b00;
  parameter [1:0] B = 2'b01;
  parameter [1:0] C = 2'b10;

  always @(w_r) begin

  // Lógica combinacional de transición
  always @(*) begin
    case (y)
      A: if (!w) Y = B; else Y = A;
      B: if (!w) Y = C; else Y = A;
      C: if (!w) Y = C; else Y = A;
      default:   Y = A;
    endcase

    case (Y)
      A: led = 1'b1;
      B: led = 1'b1;
      C: led = 1'b1;
    endcase

  end

  // Lógica secuencial de actualización de estado
  always @(negedge rst or posedge clk) begin
    if (!rst)
      y <= A;
    else
      y <= Y;
  end

  

endmodule

*/


//////////////////////////////////////////////////////////////////////////////

/*
module fsm (w,led,rst,clk);
 input wire w,rst;    //w = S2 (pin 3); rst = S1 (pin 4)
 input clk;
 output wire led;

 reg [1:0] y,Y;   

 parameter [1:0] A = 2'b00;
 parameter [1:0] B = 2'b01;
 parameter [1:0] C = 2'b10;


 //combinacional
 always @(*) begin
    case (y)
        A: if (!w) Y = B;
           else    Y = A;
        B: if (!w) Y = C;
           else    Y = A;
        C: if (!w) Y = C;
           else    Y = A;
        default:   Y = A;  
    endcase     
 end
 
 //secuencial
 always @(negedge rst, posedge clk) begin
    if (!rst)
        y <= A;
    else
        y <= Y;
 end

 assign led = ( y==C );
    
endmodule
*/  

    
