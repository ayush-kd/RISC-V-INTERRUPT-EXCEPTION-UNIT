`timescale 1ns/1ps

module exception_detection_tb;

    reg illegal_instruction;
    reg ecall_exception;
    reg breakpoint_exception;
    reg load_fault;
    reg store_fault;

    wire exception_valid;
    wire [3:0] exception_cause;

    exception_detection uut (
        .illegal_instruction(illegal_instruction),
        .ecall_exception(ecall_exception),
        .breakpoint_exception(breakpoint_exception),
        .load_fault(load_fault),
        .store_fault(store_fault),

        .exception_valid(exception_valid),
        .exception_cause(exception_cause)
    );

    initial begin

        illegal_instruction = 1'b0;
        ecall_exception = 1'b0;
        breakpoint_exception = 1'b0;
        load_fault = 1'b0;
        store_fault = 1'b0;

        #10;

        // Illegal instruction
        illegal_instruction = 1'b1;
        #10;
        illegal_instruction = 1'b0;

        // Breakpoint
        #10;
        breakpoint_exception = 1'b1;
        #10;
        breakpoint_exception = 1'b0;

        // ECALL from M-mode
        #10;
        ecall_exception = 1'b1;
        #10;
        ecall_exception = 1'b0;

        // Load access fault
        #10;
        load_fault = 1'b1;
        #10;
        load_fault = 1'b0;

        // Store/AMO access fault
        #10;
        store_fault = 1'b1;
        #10;
        store_fault = 1'b0;

        #10;

        $finish;

    end

endmodule