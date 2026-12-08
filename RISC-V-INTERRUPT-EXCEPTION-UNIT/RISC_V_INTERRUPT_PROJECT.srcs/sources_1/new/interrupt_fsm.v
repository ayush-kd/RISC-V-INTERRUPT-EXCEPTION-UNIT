`timescale 1ns/1ps

module interrupt_fsm (
    input  wire       clk,
    input  wire       reset,

    input  wire       interrupt_valid,
    input  wire       trap_done,

    output reg [2:0]  state,
    output reg        save_context,
    output reg        trap_enter,
    output reg        interrupt_active
);

    localparam IDLE   = 3'b000;
    localparam SAVE   = 3'b010;
    localparam TRAP   = 3'b011;
    localparam RETURN = 3'b100;

    // State register
    always @(posedge clk) begin

        if (reset) begin
            state <= IDLE;
        end

        else begin

            case (state)

                IDLE: begin
                    if (interrupt_valid)
                        state <= SAVE;
                    else
                        state <= IDLE;
                end

                SAVE: begin
                    state <= TRAP;
                end

                TRAP: begin
                    if (trap_done)
                        state <= RETURN;
                    else
                        state <= TRAP;
                end

                RETURN: begin
                    state <= IDLE;
                end

                default: begin
                    state <= IDLE;
                end

            endcase

        end
    end

    // Output logic
    always @(*) begin

        save_context     = 1'b0;
        trap_enter       = 1'b0;
        interrupt_active = 1'b0;

        case (state)

            IDLE: begin
                interrupt_active = 1'b0;
            end

            SAVE: begin
                save_context     = 1'b1;
                trap_enter       = 1'b1;
                interrupt_active = 1'b1;
            end

            TRAP: begin
                interrupt_active = 1'b1;
            end

            RETURN: begin
                interrupt_active = 1'b0;
            end

            default: begin
                save_context     = 1'b0;
                trap_enter       = 1'b0;
                interrupt_active = 1'b0;
            end

        endcase

    end

endmodule