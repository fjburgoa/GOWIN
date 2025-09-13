module PWM_Generator_Verilog
 (
    clk,            // 100MHz clock input 
    S1,             // input to increase 5% duty cycle 
    S2,             // input to decrease 5% duty cycle 
    PWM_OUT,        // 10MHz PWM output signal 
    LED
    );
 
 input wire clk;
 input wire S1;
 input wire S2;
 output wire PWM_OUT;
 output reg LED;


 reg[7:0] counter_PWM = 0;        // counter for creating 10Mhz PWM signal
 reg[7:0] DUTY_CYCLE  = 50;       // initial duty cycle is 50%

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

 // vary the duty cycle using the debounced buttons above
 always @(posedge clk)
 begin
   if(s1_falling==1 && DUTY_CYCLE <= 99) 
       DUTY_CYCLE <= DUTY_CYCLE + 5;// increase duty cycle by 10%
   else if(s2_falling==1 && DUTY_CYCLE>=1) 
       DUTY_CYCLE <= DUTY_CYCLE - 5;//decrease duty cycle by 10%
 end 

// Create 10MHz PWM signal with variable duty cycle controlled by 2 buttons 
 always @(posedge clk)
 begin
   counter_PWM <= counter_PWM + 1;
   if(counter_PWM>=99) 
       counter_PWM <= 0;
 end

 reg [31:0]contador = 0;

 always @(posedge clk)
   begin
        contador <= contador +1;
        if (contador == 25_000_000) begin        
            contador <= 0;
            LED = ~LED;
        end
   end






 assign PWM_OUT = counter_PWM < DUTY_CYCLE ? 1:0;

endmodule
 