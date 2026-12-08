`timescale 1ns/1ps

module interrupt_exception_unit (

    input  wire        clk,
    input  wire        reset,

  
    input  wire        timer_enable,
    input  wire        external_event,
    input  wire        software_event,

    
    input  wire        timer_int_enable,
    input  wire        external_int_enable,
    input  wire        software_int_enable,

    
    input  wire        illegal_instruction,
    input  wire        ecall_exception,
    input  wire        breakpoint_exception,
    input  wire        load_fault,
    input  wire        store_fault,

   

    input  wire [31:0] current_pc,
    input  wire [31:0] exception_value,

    
    input  wire        trap_done,

    

    output wire [31:0] mepc,
    output wire [31:0] mcause,
    output wire [31:0] mtval,
    output wire [31:0] mtvec,

    output wire        trap_taken,
    output wire [31:0] trap_vector,

    output wire        interrupt_active,
    output wire        exception_active
);

    // =====================================================
    // Interrupt source signals
    // =====================================================

    wire timer_irq;
    wire external_irq;
    wire software_irq;

    wire timer_pending;
    wire external_pending;
    wire software_pending;

    wire timer_active;
    wire external_active;
    wire software_active;

    wire [2:0] interrupt_select;
    wire       interrupt_valid;

    // =====================================================
    // Exception detector signals
    // =====================================================

    wire       detected_exception;
    wire [3:0] detected_exception_cause;

    // =====================================================
    // Latched exception information
    // =====================================================

    reg        exception_latched;
    reg [3:0]  latched_exception_cause;
    reg [31:0] latched_exception_value;

    // =====================================================
    // FSM signals
    // =====================================================

    wire [2:0] interrupt_state;
    wire [2:0] exception_state;

    wire interrupt_save_context;
    wire interrupt_trap_enter;

    wire exception_save_context;
    wire exception_trap_enter;

    // =====================================================
    // Interrupt request gating
    // =====================================================

    wire interrupt_request;

    assign interrupt_request =
        interrupt_valid && !exception_active;

    // =====================================================
    // Exception request gating
    // =====================================================

    wire exception_request;

    assign exception_request =
        exception_latched &&
        !interrupt_active &&
        !interrupt_valid;

    // =====================================================
    // Timer Interrupt
    // =====================================================

    timer_interrupt #(
        .MAX_COUNT(5)
    ) timer_unit (

        .clk(clk),
        .reset(reset),
        .timer_enable(timer_enable),

        .timer_irq(timer_irq)
    );

    // =====================================================
    // External Interrupt
    // =====================================================

    external_interrupt external_unit (

        .clk(clk),
        .reset(reset),
        .external_event(external_event),

        .external_irq(external_irq)
    );

    // =====================================================
    // Software Interrupt
    // =====================================================

    software_interrupt software_unit (

        .clk(clk),
        .reset(reset),
        .software_event(software_event),

        .software_irq(software_irq)
    );

    // =====================================================
    // Pending Register
    // =====================================================

    wire clear_timer;
    wire clear_external;
    wire clear_software;

    assign clear_timer =
        interrupt_trap_enter &&
        (interrupt_select == 3'b010);

    assign clear_external =
        interrupt_trap_enter &&
        (interrupt_select == 3'b100);

    assign clear_software =
        interrupt_trap_enter &&
        (interrupt_select == 3'b001);

    pending_register pending_unit (

        .clk(clk),
        .reset(reset),

        .timer_irq(timer_irq),
        .external_irq(external_irq),
        .software_irq(software_irq),

        .clear_timer(clear_timer),
        .clear_external(clear_external),
        .clear_software(clear_software),

        .timer_pending(timer_pending),
        .external_pending(external_pending),
        .software_pending(software_pending)
    );

    // =====================================================
    // Enable Logic
    // =====================================================

    enable_logic enable_unit (

        .timer_pending(timer_pending),
        .external_pending(external_pending),
        .software_pending(software_pending),

        .timer_enable(timer_int_enable),
        .external_enable(external_int_enable),
        .software_enable(software_int_enable),

        .timer_active(timer_active),
        .external_active(external_active),
        .software_active(software_active)
    );

    // =====================================================
    // Priority Encoder
    // =====================================================

    priority_encoder priority_unit (

        .timer_active(timer_active),
        .external_active(external_active),
        .software_active(software_active),

        .interrupt_select(interrupt_select),
        .interrupt_valid(interrupt_valid)
    );

    // =====================================================
    // Exception Detection
    // =====================================================

    exception_detection exception_detect_unit (

        .illegal_instruction(illegal_instruction),
        .ecall_exception(ecall_exception),
        .breakpoint_exception(breakpoint_exception),
        .load_fault(load_fault),
        .store_fault(store_fault),

        .exception_valid(detected_exception),
        .exception_cause(detected_exception_cause)
    );

    // =====================================================
    // Exception Latch
    // =====================================================

    always @(posedge clk) begin

        if (reset) begin

            exception_latched       <= 1'b0;
            latched_exception_cause <= 4'd0;
            latched_exception_value <= 32'd0;

        end

        else begin

            // Capture a new exception only when the unit
            // is not already handling an interrupt/exception.
            if (!exception_latched &&
                detected_exception &&
                !interrupt_valid &&
                !interrupt_active &&
                !exception_active) begin

                exception_latched       <= 1'b1;
                latched_exception_cause <= detected_exception_cause;
                latched_exception_value <= exception_value;

            end

            // Exception has reached trap entry.
            else if (exception_trap_enter) begin

                exception_latched <= 1'b0;

            end

        end

    end

    // =====================================================
    // Interrupt FSM
    // =====================================================

    interrupt_fsm interrupt_control (

        .clk(clk),
        .reset(reset),

        .interrupt_valid(interrupt_request),
        .trap_done(trap_done),

        .state(interrupt_state),
        .save_context(interrupt_save_context),
        .trap_enter(interrupt_trap_enter),
        .interrupt_active(interrupt_active)
    );

    // =====================================================
    // Exception FSM
    // =====================================================

    exception_fsm exception_control (

        .clk(clk),
        .reset(reset),

        .exception_valid(exception_request),
        .trap_done(trap_done),

        .state(exception_state),
        .save_context(exception_save_context),
        .trap_enter(exception_trap_enter),
        .exception_active(exception_active)
    );

    // =====================================================
    // CSR / Trap Logic
    // =====================================================

    csr_trap_logic csr_unit (

        .clk(clk),
        .reset(reset),

        .trap_enter(
            interrupt_trap_enter |
            exception_trap_enter
        ),

        .trap_done(trap_done),

        .interrupt_valid(interrupt_request),
        .interrupt_select(interrupt_select),

        .exception_valid(exception_latched),
        .exception_cause(latched_exception_cause),

        .current_pc(current_pc),
        .exception_value(latched_exception_value),

        .mepc(mepc),
        .mcause(mcause),
        .mtval(mtval),
        .mtvec(mtvec),

        .trap_taken(trap_taken),
        .trap_vector(trap_vector)
    );

endmodule