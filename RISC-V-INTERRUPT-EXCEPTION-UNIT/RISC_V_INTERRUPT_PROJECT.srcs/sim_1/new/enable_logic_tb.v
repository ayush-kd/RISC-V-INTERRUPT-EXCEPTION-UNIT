`timescale 1ns/1ps

module enable_logic_tb;

    reg timer_pending;
    reg external_pending;
    reg software_pending;

    reg timer_enable;
    reg external_enable;
    reg software_enable;

    wire timer_active;
    wire external_active;
    wire software_active;

    enable_logic uut (
        .timer_pending(timer_pending),
        .external_pending(external_pending),
        .software_pending(software_pending),

        .timer_enable(timer_enable),
        .external_enable(external_enable),
        .software_enable(software_enable),

        .timer_active(timer_active),
        .external_active(external_active),
        .software_active(software_active)
    );

    initial begin

        timer_pending = 1'b0;
        external_pending = 1'b0;
        software_pending = 1'b0;

        timer_enable = 1'b0;
        external_enable = 1'b0;
        software_enable = 1'b0;

        #10;

        // Timer
        timer_pending = 1'b1;
        timer_enable = 1'b1;

        #10;

        // External
        external_pending = 1'b1;
        external_enable = 1'b1;

        #10;

        // Software
        software_pending = 1'b1;
        software_enable = 1'b1;

        #10;

        // Disable timer
        timer_enable = 1'b0;

        #10;

        // Disable external
        external_enable = 1'b0;

        #10;

        // Disable software
        software_enable = 1'b0;

        #10;

        $finish;

    end

endmodule