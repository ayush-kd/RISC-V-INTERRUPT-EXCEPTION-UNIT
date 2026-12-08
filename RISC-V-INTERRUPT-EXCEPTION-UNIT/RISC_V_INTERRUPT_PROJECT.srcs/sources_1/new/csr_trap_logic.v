`timescale 1ns/1ps

module csr_trap_logic (
    input  wire        clk,
    input  wire        reset,

    input  wire        trap_enter,
    input  wire        trap_done,

    input  wire        interrupt_valid,
    input  wire [2:0]  interrupt_select,

    input  wire        exception_valid,
    input  wire [3:0]  exception_cause,

    input  wire [31:0] current_pc,
    input  wire [31:0] exception_value,

    output reg [31:0]  mepc,
    output reg [31:0]  mcause,
    output reg [31:0]  mtval,
    output reg [31:0]  mtvec,

    output reg         trap_taken,
    output reg [31:0]  trap_vector
);

    // Standard RISC-V machine interrupt causes
    localparam CAUSE_SOFTWARE = 32'd3;
    localparam CAUSE_TIMER    = 32'd7;
    localparam CAUSE_EXTERNAL = 32'd11;

    // MSB = Interrupt bit in mcause
    localparam INTERRUPT_BIT  = 32'h80000000;

    always @(posedge clk) begin

        if (reset) begin

            mepc        <= 32'd0;
            mcause      <= 32'd0;
            mtval       <= 32'd0;

            // Direct mode, BASE = 0x100
            mtvec       <= 32'h00000100;

            trap_taken  <= 1'b0;
            trap_vector <= 32'd0;

        end

        else begin

            trap_taken <= 1'b0;

            // -----------------------------------------
            // Trap Entry
            // -----------------------------------------

            if (trap_enter) begin

                mepc <= current_pc;

                // Interrupt has priority if both are presented
                if (interrupt_valid) begin

                    case (interrupt_select)

                        3'b001: begin
                            mcause <= INTERRUPT_BIT | CAUSE_SOFTWARE;
                        end

                        3'b010: begin
                            mcause <= INTERRUPT_BIT | CAUSE_TIMER;
                        end

                        3'b100: begin
                            mcause <= INTERRUPT_BIT | CAUSE_EXTERNAL;
                        end

                        default: begin
                            mcause <= INTERRUPT_BIT;
                        end

                    endcase

                    mtval <= 32'd0;

                end

                else if (exception_valid) begin

                    mcause <= {28'd0, exception_cause};
                    mtval  <= exception_value;

                end

                else begin

                    mcause <= 32'd0;
                    mtval  <= 32'd0;

                end

                // Direct mtvec mode
                trap_vector <= mtvec;
                trap_taken  <= 1'b1;

            end

            // -----------------------------------------
            // MRET / Trap Return
            // -----------------------------------------

            else if (trap_done) begin

                trap_taken  <= 1'b0;
                trap_vector <= mepc;

            end

        end

    end

endmodule