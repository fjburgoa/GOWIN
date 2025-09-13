module freq_div24 (
    input wire clk,      // 27MHz clock input
    input wire rst_n,    // Active-low reset
    output wire led  // Connect to board LED
);

    reg [22:0] counter;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            counter <= 23'd0;
        else
            counter <= counter + 23'd1;
    end

    assign led = counter[22];  // MSB drives LED

endmodule
 