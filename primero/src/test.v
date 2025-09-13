module top (
    input wire button1,             // BTN 1
    input wire button2,             // BTN 2
    output wire [1:0] leds          // LED
);



   assign leds[0] = !(button1 & button2); 
   assign leds[1] = (button2 | button1); 


endmodule