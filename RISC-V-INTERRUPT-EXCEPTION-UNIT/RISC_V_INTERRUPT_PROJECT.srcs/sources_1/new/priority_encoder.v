`timescale 1ns/1ps

module priority_encoder (
    input  wire timer_active,
    input  wire external_active,
    input  wire software_active,

    output reg [2:0] interrupt_select,
    output reg       interrupt_valid
);

    always @(*) begin

        interrupt_select = 3'b000;
        interrupt_valid  = 1'b0;

        // Machine interrupt priority:
        // External > Software > Timer

        if (external_active) begin
            interrupt_select = 3'b100;
            interrupt_valid  = 1'b1;
        end

        else if (software_active) begin
            interrupt_select = 3'b001;
            interrupt_valid  = 1'b1;
        end

        else if (timer_active) begin
            interrupt_select = 3'b010;
            interrupt_valid  = 1'b1;
        end

    end

endmodule