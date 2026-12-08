`timescale 1ns/1ps

module timer_interrupt #(
    parameter MAX_COUNT = 5
)(
    input  wire clk,
    input  wire reset,
    input  wire timer_enable,

    output reg timer_irq
);

    reg [31:0] count;

    always @(posedge clk) begin

        // Reset
        if (reset) begin
            count     <= 32'd0;
            timer_irq <= 1'b0;
        end

        // Timer enabled
        else if (timer_enable) begin

            // Counter reached limit
            if (count == MAX_COUNT - 1) begin
                count     <= 32'd0;
                timer_irq <= 1'b1;
            end

            // Continue counting
            else begin
                count     <= count + 1'b1;
                timer_irq <= 1'b0;
            end

        end

        // Timer disabled
        else begin
            count     <= 32'd0;
            timer_irq <= 1'b0;
        end

    end

endmodule