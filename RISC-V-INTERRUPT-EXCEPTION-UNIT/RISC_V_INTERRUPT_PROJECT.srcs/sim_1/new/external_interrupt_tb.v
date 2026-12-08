`timescale 1ns/1ps

module external_interrupt_tb;

    reg clk;
    reg reset;
    reg external_event;

    wire external_irq;

    external_interrupt uut (
        .clk(clk),
        .reset(reset),
        .external_event(external_event),
        .external_irq(external_irq)
    );

    always #5 clk = ~clk;

    initial begin

        clk = 1'b0;
        reset = 1'b1;
        external_event = 1'b0;

        #10;

        reset = 1'b0;

        #20;

        external_event = 1'b1;
        #10;

        external_event = 1'b0;

        #30;

        external_event = 1'b1;
        #10;

        external_event = 1'b0;

        #30;

        $finish;

    end

endmodule