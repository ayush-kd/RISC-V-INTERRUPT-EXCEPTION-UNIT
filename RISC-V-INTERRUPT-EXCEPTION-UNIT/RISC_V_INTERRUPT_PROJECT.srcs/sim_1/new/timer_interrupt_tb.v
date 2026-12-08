`timescale 1ns/1ps

module timer_interrupt_tb;

    reg clk;
    reg reset;
    reg timer_enable;

    wire timer_irq;

    // Instantiate Timer Interrupt
    timer_interrupt #(
        .MAX_COUNT(5)
    ) uut (
        .clk(clk),
        .reset(reset),
        .timer_enable(timer_enable),
        .timer_irq(timer_irq)
    );

    // Clock generation
    always #5 clk = ~clk;

    initial begin

        // Initial values
        clk = 1'b0;
        reset = 1'b1;
        timer_enable = 1'b0;

        // Reset for 10 ns
        #10;

        // Start timer
        reset = 1'b0;
        timer_enable = 1'b1;

        // Run timer
        #70;

        // Stop timer
        timer_enable = 1'b0;

        #20;

        $finish;

    end

endmodule