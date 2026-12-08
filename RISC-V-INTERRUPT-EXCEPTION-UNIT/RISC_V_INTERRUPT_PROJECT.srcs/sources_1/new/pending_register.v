`timescale 1ns/1ps

module pending_register (
    input  wire clk,
    input  wire reset,

    input  wire timer_irq,
    input  wire external_irq,
    input  wire software_irq,

    input  wire clear_timer,
    input  wire clear_external,
    input  wire clear_software,

    output reg timer_pending,
    output reg external_pending,
    output reg software_pending
);

    always @(posedge clk) begin
        if (reset) begin
            timer_pending    <= 1'b0;
            external_pending <= 1'b0;
            software_pending <= 1'b0;
        end
        else begin

            // ------------------------------------------------
            // TIMER PENDING
            // Clear has priority over a new timer IRQ
            // ------------------------------------------------
            if (clear_timer)
                timer_pending <= 1'b0;
            else if (timer_irq)
                timer_pending <= 1'b1;

            // ------------------------------------------------
            // EXTERNAL PENDING
            // Clear has priority over a new external IRQ
            // ------------------------------------------------
            if (clear_external)
                external_pending <= 1'b0;
            else if (external_irq)
                external_pending <= 1'b1;

            // ------------------------------------------------
            // SOFTWARE PENDING
            // Clear has priority over a new software IRQ
            // ------------------------------------------------
            if (clear_software)
                software_pending <= 1'b0;
            else if (software_irq)
                software_pending <= 1'b1;

        end
    end

endmodule