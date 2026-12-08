`timescale 1ns/1ps

module external_interrupt (
    input  wire clk,
    input  wire reset,
    input  wire external_event,

    output reg external_irq
);

    localparam IDLE   = 2'b00;
    localparam ASSERT = 2'b01;
    localparam CLEAR  = 2'b10;

    reg [1:0] state;

    always @(posedge clk) begin

        if (reset) begin
            state        <= IDLE;
            external_irq <= 1'b0;
        end

        else begin

            case (state)

                IDLE: begin
                    external_irq <= 1'b0;

                    if (external_event)
                        state <= ASSERT;
                    else
                        state <= IDLE;
                end

                ASSERT: begin
                    external_irq <= 1'b1;
                    state <= CLEAR;
                end

                CLEAR: begin
                    external_irq <= 1'b0;
                    state <= IDLE;
                end

                default: begin
                    state        <= IDLE;
                    external_irq <= 1'b0;
                end

            endcase

        end
    end

endmodule