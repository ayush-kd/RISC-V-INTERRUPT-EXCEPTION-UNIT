`timescale 1ns/1ps

module exception_fsm_tb;

    reg clk;
    reg reset;

    reg exception_valid;
    reg trap_done;

    wire [2:0] state;
    wire save_context;
    wire trap_enter;
    wire exception_active;

    exception_fsm uut (
        .clk(clk),
        .reset(reset),

        .exception_valid(exception_valid),
        .trap_done(trap_done),

        .state(state),
        .save_context(save_context),
        .trap_enter(trap_enter),
        .exception_active(exception_active)
    );

    always #5 clk = ~clk;

    initial begin

        clk = 1'b0;
        reset = 1'b1;

        exception_valid = 1'b0;
        trap_done = 1'b0;

        #10;

        reset = 1'b0;

        // Generate exception
        #10;
        exception_valid = 1'b1;

        #20;
        exception_valid = 1'b0;

        // Trap handler execution
        #30;
        trap_done = 1'b1;

        #10;
        trap_done = 1'b0;

        #30;

        $finish;

    end

endmodule