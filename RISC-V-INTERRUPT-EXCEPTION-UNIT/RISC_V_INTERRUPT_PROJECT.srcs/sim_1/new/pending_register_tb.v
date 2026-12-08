`timescale 1ns/1ps

module pending_register_tb;

    reg clk;
    reg reset;

    reg timer_irq;
    reg external_irq;
    reg software_irq;

    reg clear_timer;
    reg clear_external;
    reg clear_software;

    wire timer_pending;
    wire external_pending;
    wire software_pending;

    pending_register uut (
        .clk(clk),
        .reset(reset),

        .timer_irq(timer_irq),
        .external_irq(external_irq),
        .software_irq(software_irq),

        .clear_timer(clear_timer),
        .clear_external(clear_external),
        .clear_software(clear_software),

        .timer_pending(timer_pending),
        .external_pending(external_pending),
        .software_pending(software_pending)
    );

    always #5 clk = ~clk;

    initial begin

        clk = 1'b0;
        reset = 1'b1;

        timer_irq = 1'b0;
        external_irq = 1'b0;
        software_irq = 1'b0;

        clear_timer = 1'b0;
        clear_external = 1'b0;
        clear_software = 1'b0;

        #10;

        reset = 1'b0;

        // Timer interrupt
        #10;
        timer_irq = 1'b1;
        #10;
        timer_irq = 1'b0;

        // External interrupt
        #20;
        external_irq = 1'b1;
        #10;
        external_irq = 1'b0;

        // Software interrupt
        #20;
        software_irq = 1'b1;
        #10;
        software_irq = 1'b0;

        // Clear timer pending
        #20;
        clear_timer = 1'b1;
        #10;
        clear_timer = 1'b0;

        // Clear external pending
        #10;
        clear_external = 1'b1;
        #10;
        clear_external = 1'b0;

        // Clear software pending
        #10;
        clear_software = 1'b1;
        #10;
        clear_software = 1'b0;

        #20;

        $finish;

    end

endmodule