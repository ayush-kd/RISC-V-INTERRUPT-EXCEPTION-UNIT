`timescale 1ns/1ps

module enable_logic (
    input  wire timer_pending,
    input  wire external_pending,
    input  wire software_pending,

    input  wire timer_enable,
    input  wire external_enable,
    input  wire software_enable,

    output wire timer_active,
    output wire external_active,
    output wire software_active
);

    assign timer_active =
        timer_pending && timer_enable;

    assign external_active =
        external_pending && external_enable;

    assign software_active =
        software_pending && software_enable;

endmodule