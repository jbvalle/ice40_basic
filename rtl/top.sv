module top (
    input  wire clk,    // 12MHz onboard clock
    output wire led_r,  // Red LED (active-high)
    output wire led_g   // Green LED (active-high)
);

// 24-bit counter (0.7Hz blink @ 12MHz)
logic [24:0] counter;

always_ff @(posedge clk)
    counter <= counter + 1;

assign led_r = counter[24];     // Slow blink
assign led_g = ~counter[24];    // Inverted phase

endmodule
