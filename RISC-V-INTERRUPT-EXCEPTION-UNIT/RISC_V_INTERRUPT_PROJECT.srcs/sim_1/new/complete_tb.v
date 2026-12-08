`timescale 1ns/1ps

module complete_tb;

    reg clk;
    reg reset;

    reg timer_enable;
    reg external_event;
    reg software_event;

    reg timer_int_enable;
    reg external_int_enable;
    reg software_int_enable;

    reg illegal_instruction;
    reg ecall_exception;
    reg breakpoint_exception;
    reg load_fault;
    reg store_fault;

    reg [31:0] current_pc;
    reg [31:0] exception_value;

    reg trap_done;

    wire [31:0] mepc;
    wire [31:0] mcause;
    wire [31:0] mtval;
    wire [31:0] mtvec;

    wire trap_taken;
    wire [31:0] trap_vector;

    wire interrupt_active;
    wire exception_active;
    
    // =====================================================
    // DUT
    // =====================================================

    interrupt_exception_unit uut (

        .clk(clk),
        .reset(reset),

        .timer_enable(timer_enable),
        .external_event(external_event),
        .software_event(software_event),

        .timer_int_enable(timer_int_enable),
        .external_int_enable(external_int_enable),
        .software_int_enable(software_int_enable),

        .illegal_instruction(illegal_instruction),
        .ecall_exception(ecall_exception),
        .breakpoint_exception(breakpoint_exception),
        .load_fault(load_fault),
        .store_fault(store_fault),

        .current_pc(current_pc),
        .exception_value(exception_value),

        .trap_done(trap_done),

        .mepc(mepc),
        .mcause(mcause),
        .mtval(mtval),
        .mtvec(mtvec),

        .trap_taken(trap_taken),
        .trap_vector(trap_vector),

        .interrupt_active(interrupt_active),
        .exception_active(exception_active)
    );


    // =====================================================
    // Clock
    // =====================================================

    always #5 clk = ~clk;


    // =====================================================
    // Trap checking task
    // =====================================================

    task check_trap;

        input [31:0] expected_mcause;
        input [31:0] expected_mepc;
        input [31:0] expected_mtval;

        begin

            // Wait for trap entry
            wait (trap_taken === 1'b1);

            #1;

            if (mcause !== expected_mcause) begin
                $display(
                    "ERROR: mcause = %h, expected = %h",
                    mcause,
                    expected_mcause
                );
                $fatal;
            end

            if (mepc !== expected_mepc) begin
                $display(
                    "ERROR: mepc = %h, expected = %h",
                    mepc,
                    expected_mepc
                );
                $fatal;
            end

            if (mtval !== expected_mtval) begin
                $display(
                    "ERROR: mtval = %h, expected = %h",
                    mtval,
                    expected_mtval
                );
                $fatal;
            end

            if (trap_vector !== 32'h00000100) begin
                $display(
                    "ERROR: trap_vector = %h, expected = 00000100",
                    trap_vector
                );
                $fatal;
            end

            $display(
                "PASS: mcause=%h  mepc=%h  mtval=%h",
                mcause,
                mepc,
                mtval
            );

            // Simulate MRET
            #9;

            trap_done = 1'b1;

            #10;

            trap_done = 1'b0;

            #20;

        end

    endtask


    // =====================================================
    // Main test
    // =====================================================

    initial begin

        // Initial values
        clk = 1'b0;
        reset = 1'b1;

        timer_enable = 1'b0;
        external_event = 1'b0;
        software_event = 1'b0;

        timer_int_enable = 1'b0;
        external_int_enable = 1'b0;
        software_int_enable = 1'b0;

        illegal_instruction = 1'b0;
        ecall_exception = 1'b0;
        breakpoint_exception = 1'b0;
        load_fault = 1'b0;
        store_fault = 1'b0;

        current_pc = 32'h00001000;
        exception_value = 32'h00000000;

        trap_done = 1'b0;


        // =================================================
        // RESET
        // =================================================

        #20;

        reset = 1'b0;


        // Enable all interrupt types
        timer_int_enable = 1'b1;
        external_int_enable = 1'b1;
        software_int_enable = 1'b1;


        // =================================================
        // TEST 1: TIMER INTERRUPT
        // mcause = 0x80000007
        // =================================================

       // TIMER
current_pc = 32'h00001000;
timer_enable = 1'b1;

// Wait for the timer trap first
wait (trap_taken === 1'b1);

// Stop the timer immediately so it cannot generate
// another timer interrupt during the remaining tests.
timer_enable = 1'b0;

#1;

if (mcause !== 32'h80000007) begin
    $display(
        "ERROR: mcause = %h, expected = 80000007",
        mcause
    );
    $fatal;
end

if (mepc !== 32'h00001000) begin
    $display(
        "ERROR: mepc = %h, expected = 00001000",
        mepc
    );
    $fatal;
end

if (mtval !== 32'h00000000) begin
    $display(
        "ERROR: mtval = %h, expected = 00000000",
        mtval
    );
    $fatal;
end

if (trap_vector !== 32'h00000100) begin
    $display(
        "ERROR: trap_vector = %h, expected = 00000100",
        trap_vector
    );
    $fatal;
end

$display(
    "PASS: mcause=%h  mepc=%h  mtval=%h",
    mcause, mepc, mtval
);

// Complete the timer trap
#9;
trap_done = 1'b1;

#10;
trap_done = 1'b0;

#20;


        // =================================================
        // TEST 2: SOFTWARE INTERRUPT
        // mcause = 0x80000003
        // =================================================

        current_pc = 32'h00002000;

        software_event = 1'b1;

        #10;

        software_event = 1'b0;

        check_trap(
            32'h80000003,
            32'h00002000,
            32'h00000000
        );


        // =================================================
        // TEST 3: EXTERNAL INTERRUPT
        // mcause = 0x8000000B
        // =================================================

        current_pc = 32'h00003000;

        external_event = 1'b1;

        #10;

        external_event = 1'b0;

        check_trap(
            32'h8000000B,
            32'h00003000,
            32'h00000000
        );


        // =================================================
        // TEST 4: ILLEGAL INSTRUCTION
        // mcause = 2
        // =================================================

        current_pc = 32'h00004000;

        exception_value = 32'hDEADBEEF;

        illegal_instruction = 1'b1;

        #10;

        illegal_instruction = 1'b0;

        check_trap(
            32'h00000002,
            32'h00004000,
            32'hDEADBEEF
        );


        // =================================================
        // TEST 5: ECALL FROM M-MODE
        // mcause = 11
        // =================================================

        current_pc = 32'h00005000;

        exception_value = 32'h00000000;

        ecall_exception = 1'b1;

        #10;

        ecall_exception = 1'b0;

        check_trap(
            32'h0000000B,
            32'h00005000,
            32'h00000000
        );


        // =================================================
        // TEST 6: BREAKPOINT
        // mcause = 3
        // =================================================

        current_pc = 32'h00006000;

        breakpoint_exception = 1'b1;

        #10;

        breakpoint_exception = 1'b0;

        check_trap(
            32'h00000003,
            32'h00006000,
            32'h00000000
        );
        
        
        // =================================================
        // TEST COMPLETE
        // =================================================

        $display("---------------------------------------------");
        $display("ALL RISC-V TRAP TESTS PASSED");
        $display("---------------------------------------------");

        #20;

        $finish;

    end

endmodule