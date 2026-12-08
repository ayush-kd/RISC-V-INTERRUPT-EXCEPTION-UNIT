`timescale 1ns/1ps

module software_interrupt (
    input  wire clk,
    input  wire reset,
    input  wire software_event,

    output reg software_irq
);

    localparam IDLE   = 2'b00;
    localparam ASSERT = 2'b01;
    localparam CLEAR  = 2'b10;

    reg [1:0] state;

    always @(posedge clk) begin

        if (reset) begin
            state        <= IDLE;
            software_irq <= 1'b0;
        end

        else begin

            case (state)

                IDLE: begin
                    software_irq <= 1'b0;

                    if (software_event)
                        state <= ASSERT;
                    else
                        state <= IDLE;
                end

                ASSERT: begin
                    software_irq <= 1'b1;
                    state <= CLEAR;
                end

                CLEAR: begin
                    software_irq <= 1'b0;
                    state <= IDLE;
                end

                default: begin
                    state        <= IDLE;
                    software_irq <= 1'b0;
                end

            endcase

        end
    end

endmodule