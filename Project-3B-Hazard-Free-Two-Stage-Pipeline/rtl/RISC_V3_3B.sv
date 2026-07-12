`timescale 1ps / 1ps
module RISC_V3_3B 
(
    input  logic        SYS_CLOCK,
    input  logic        RST,
    output logic [31:0] ACCUM_R
);

logic [31:0] PM_OUT;
logic [31:0] DM_OUT;
logic [31:0] DM_IN;
logic [3:0]  PC;
logic [3:0]  DM_ADDR;
logic        DM_WR;

PROCESSOR_V3_3B PC1 
(
    .SYS_CLOCK (SYS_CLOCK),
    .RST       (RST),
    .PM_OUT    (PM_OUT),
    .DM_OUT    (DM_OUT),
    .DM_IN     (DM_IN),
    .PC        (PC),
    .DM_ADDR   (DM_ADDR),
    .DM_WR     (DM_WR),
    .ACCUM_R   (ACCUM_R)
);

PROG_MEM PM 
(
    .PC     (PC),
    .PM_OUT (PM_OUT)
);

DATA_MEM DM 
(
    .SYS_CLOCK (SYS_CLOCK),
    .RST       (RST),
    .DM_WR     (DM_WR),
    .DM_ADDR   (DM_ADDR),
    .DM_IN     (DM_IN),
    .DM_OUT    (DM_OUT)
);

endmodule