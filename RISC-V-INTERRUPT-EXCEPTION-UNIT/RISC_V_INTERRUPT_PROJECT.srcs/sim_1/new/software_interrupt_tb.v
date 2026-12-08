`timescale 1ns/1ps

module software_interrupt_tb;

    reg clk;
    reg reset;
    reg software_event;

    wire software_irq;

    software_interrupt uut (
        .clk(clk),
        .reset(reset),
        .software_event(software_event),
        .software_irq(software_irq)
    );

    always #5 clk = ~clk;

    initial begin

        clk = 1'b0;
        reset = 1'b1;
        software_event = 1'b0;

        #10;

        reset = 1'b0;

        #20;

        software_event = 1'b1;
        #10;

        software_event = 1'b0;

        #30;

        software_event = 1'b1;
        #10;

        software_event = 1'b0;

        #30;

        $finish;

    end

endmodule