`timescale 1ns/1ps

module exception_detection (
    input  wire        illegal_instruction,
    input  wire        ecall_exception,
    input  wire        breakpoint_exception,
    input  wire        load_fault,
    input  wire        store_fault,

    output reg         exception_valid,
    output reg [3:0]   exception_cause
);

    always @(*) begin

        exception_valid = 1'b0;
        exception_cause = 4'd0;

        if (illegal_instruction) begin
            exception_valid = 1'b1;
            exception_cause = 4'd2;
        end

        else if (breakpoint_exception) begin
            exception_valid = 1'b1;
            exception_cause = 4'd3;
        end

        else if (ecall_exception) begin
            exception_valid = 1'b1;
            exception_cause = 4'd11;
        end

        else if (load_fault) begin
            exception_valid = 1'b1;
            exception_cause = 4'd5;
        end

        else if (store_fault) begin
            exception_valid = 1'b1;
            exception_cause = 4'd7;
        end

    end

endmodule