`timescale 1ns/1ps

module interrupt_fsm_tb;

    reg clk;
    reg reset;

    reg interrupt_valid;
    reg trap_done;

    wire [2:0] state;
    wire save_context;
    wire trap_enter;
    wire interrupt_active;

    interrupt_fsm uut (
        .clk(clk),
        .reset(reset),

        .interrupt_valid(interrupt_valid),
        .trap_done(trap_done),

        .state(state),
        .save_context(save_context),
        .trap_enter(trap_enter),
        .interrupt_active(interrupt_active)
    );

    always #5 clk = ~clk;

    initial begin

        clk = 1'b0;
        reset = 1'b1;

        interrupt_valid = 1'b0;
        trap_done = 1'b0;

        #10;

        reset = 1'b0;

        // Interrupt request
        #10;
        interrupt_valid = 1'b1;

        #20;
        interrupt_valid = 1'b0;

        // Trap handler execution
        #30;
        trap_done = 1'b1;

        #10;
        trap_done = 1'b0;

        #30;

        $finish;

    end

endmodule