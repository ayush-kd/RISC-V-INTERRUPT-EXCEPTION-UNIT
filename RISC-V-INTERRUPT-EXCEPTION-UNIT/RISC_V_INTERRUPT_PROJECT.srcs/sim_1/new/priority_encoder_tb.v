`timescale 1ns/1ps

module priority_encoder_tb;

    reg timer_active;
    reg external_active;
    reg software_active;

    wire [2:0] interrupt_select;
    wire       interrupt_valid;

    priority_encoder uut (
        .timer_active(timer_active),
        .external_active(external_active),
        .software_active(software_active),

        .interrupt_select(interrupt_select),
        .interrupt_valid(interrupt_valid)
    );

    initial begin

        timer_active    = 1'b0;
        external_active = 1'b0;
        software_active = 1'b0;

        #10;

        // Software interrupt
        software_active = 1'b1;
        #10;

        software_active = 1'b0;

        // Timer interrupt
        timer_active = 1'b1;
        #10;

        // External + Timer
        external_active = 1'b1;
        #10;

        // All three active
        software_active = 1'b1;
        #10;

        // Only external
        timer_active = 1'b0;
        software_active = 1'b0;
        #10;

        // No interrupt
        external_active = 1'b0;
        #10;

        $finish;

    end

endmodule