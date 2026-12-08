`timescale 1ns/1ps

module csr_trap_logic_tb;

    reg clk;
    reg reset;

    reg trap_enter;
    reg trap_done;

    reg interrupt_valid;
    reg [2:0] interrupt_select;

    reg exception_valid;
    reg [3:0] exception_cause;

    reg [31:0] current_pc;
    reg [31:0] exception_value;

    wire [31:0] mepc;
    wire [31:0] mcause;
    wire [31:0] mtval;
    wire [31:0] mtvec;

    wire trap_taken;
    wire [31:0] trap_vector;

    csr_trap_logic uut (
        .clk(clk),
        .reset(reset),

        .trap_enter(trap_enter),
        .trap_done(trap_done),

        .interrupt_valid(interrupt_valid),
        .interrupt_select(interrupt_select),

        .exception_valid(exception_valid),
        .exception_cause(exception_cause),

        .current_pc(current_pc),
        .exception_value(exception_value),

        .mepc(mepc),
        .mcause(mcause),
        .mtval(mtval),
        .mtvec(mtvec),

        .trap_taken(trap_taken),
        .trap_vector(trap_vector)
    );

    always #5 clk = ~clk;

    initial begin

        clk = 1'b0;
        reset = 1'b1;

        trap_enter = 1'b0;
        trap_done = 1'b0;

        interrupt_valid = 1'b0;
        interrupt_select = 3'b000;

        exception_valid = 1'b0;
        exception_cause = 4'd0;

        current_pc = 32'h00001000;
        exception_value = 32'h00000000;

        #10;

        reset = 1'b0;

        // --------------------------------
        // Timer interrupt trap
        // --------------------------------

        #10;

        current_pc = 32'h00002000;
        interrupt_valid = 1'b1;
        interrupt_select = 3'b010;
        trap_enter = 1'b1;

        #10;

        trap_enter = 1'b0;
        interrupt_valid = 1'b0;

        #20;

        // --------------------------------
        // Exception trap
        // --------------------------------

        current_pc = 32'h00003000;
        exception_valid = 1'b1;
        exception_cause = 4'd2;
        exception_value = 32'hDEADBEEF;
        trap_enter = 1'b1;

        #10;

        trap_enter = 1'b0;
        exception_valid = 1'b0;

        #20;

        // --------------------------------
        // Trap return
        // --------------------------------

        trap_done = 1'b1;

        #10;

        trap_done = 1'b0;

        #20;

        $finish;

    end

endmodule