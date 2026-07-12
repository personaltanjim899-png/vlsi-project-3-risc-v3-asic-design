`timescale 1ns / 1ps

module RISC_V3 (
    input  logic        SYS_CLOCK,
    input  logic        RST,
    output logic [31:0] ACCUM_R,
    output logic [3:0]  PC_OUT,
    output logic [31:0] PM_OUT_OUT,
    output logic [3:0]  DM_ADDR_OUT,
    output logic        DM_WR_OUT,
    output logic [31:0] DM_IN_OUT,
    output logic [31:0] DM_OUT_OUT
);

logic [31:0] PM_OUT;
logic [31:0] DM_OUT;
logic [31:0] DM_IN;
logic [3:0]  PC;
logic [3:0]  DM_ADDR;
logic        DM_WR;

PROCESSOR_V3 PC1 (
    .SYS_CLOCK(SYS_CLOCK),
    .RST(RST),
    .PM_OUT(PM_OUT),
    .DM_OUT(DM_OUT),
    .DM_IN(DM_IN),
    .PC(PC),
    .DM_ADDR(DM_ADDR),
    .DM_WR(DM_WR),
    .ACCUM_R(ACCUM_R)
);

PROG_MEM PM (
    .PC(PC),
    .PM_OUT(PM_OUT)
);

DATA_MEM DM (
    .SYS_CLOCK(SYS_CLOCK),
    .RST(RST),
    .DM_WR(DM_WR),
    .DM_ADDR(DM_ADDR),
    .DM_IN(DM_IN),
    .DM_OUT(DM_OUT)
);

always_ff @(posedge SYS_CLOCK)
begin
    if (RST)
    begin
        PC_OUT      <= '0;
        PM_OUT_OUT  <= '0;
        DM_ADDR_OUT <= '0;
        DM_WR_OUT   <= '0;
        DM_IN_OUT   <= '0;
        DM_OUT_OUT  <= '0;
    end
    else
    begin
        PC_OUT      <= PC;
        PM_OUT_OUT  <= PM_OUT;
        DM_ADDR_OUT <= DM_ADDR;
        DM_WR_OUT   <= DM_WR;
        DM_IN_OUT   <= DM_IN;
        DM_OUT_OUT  <= DM_OUT;
    end
end

endmodule