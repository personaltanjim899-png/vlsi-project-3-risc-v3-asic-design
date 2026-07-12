`timescale 1ps / 1ps

module RISC_V3_tb;

logic SYS_CLOCK;
logic RST;
logic [31:0] ACCUM_R;

RISC_V3 DUV (
    .SYS_CLOCK(SYS_CLOCK),
    .RST(RST),
    .ACCUM_R(ACCUM_R)
);

initial
begin
    $timeformat(-9, 0, " ns", 0);
end

time CLK_PERIOD = 10ns;

initial
begin
    SYS_CLOCK = 0;

    forever
    begin
        #(CLK_PERIOD / 2);
        SYS_CLOCK = ~SYS_CLOCK;
    end
end

time RST_OFFSET = 2ns;
time RST_WIDTH  = 5ns;

initial
begin
    RST = '0;
    #RST_OFFSET;
    RST = '1;
    #RST_WIDTH;
    RST = '0;
end

logic [2:0]  PSTATE;
logic [3:0]  PC;
logic [31:0] PM_OUT;
logic [31:0] IR;

logic [3:0]  RF_WR_ADDR;
logic [3:0]  RF_RD_ADDR1;
logic [3:0]  RF_RD_ADDR2;
logic [31:0] RF_Q1;
logic [31:0] RF_Q2;
logic [31:0] IMM_DATA;
logic [31:0] ALU_OUT;
logic        RF_WR;
logic [31:0] RF_IN;
logic [31:0] RF [15:0];

logic [3:0]  DM_ADDR;
logic        DM_WR;
logic [31:0] DM_IN;
logic [31:0] D_MEM [15:0];
logic [31:0] DM_OUT;

assign PM_OUT  = RISC_V3_tb.DUV.PM_OUT;
assign DM_OUT  = RISC_V3_tb.DUV.DM_OUT;
assign DM_IN   = RISC_V3_tb.DUV.DM_IN;
assign PC      = RISC_V3_tb.DUV.PC;
assign DM_ADDR = RISC_V3_tb.DUV.DM_ADDR;
assign DM_WR   = RISC_V3_tb.DUV.DM_WR;

assign ALU_OUT     = RISC_V3_tb.DUV.PC1.ALU_OUT;
assign IR          = RISC_V3_tb.DUV.PC1.IR;
assign RF_IN       = RISC_V3_tb.DUV.PC1.RF_IN;
assign RF_Q1       = RISC_V3_tb.DUV.PC1.RF_Q1;
assign RF_Q2       = RISC_V3_tb.DUV.PC1.RF_Q2;
assign RF_WR_ADDR  = RISC_V3_tb.DUV.PC1.RF_WR_ADDR;
assign RF_RD_ADDR1 = RISC_V3_tb.DUV.PC1.RF_RD_ADDR1;
assign RF_RD_ADDR2 = RISC_V3_tb.DUV.PC1.RF_RD_ADDR2;
assign IMM_DATA    = RISC_V3_tb.DUV.PC1.IMM_DATA;
assign RF_WR       = RISC_V3_tb.DUV.PC1.RF_WR;
assign RF          = RISC_V3_tb.DUV.PC1.RF;
assign PSTATE      = RISC_V3_tb.DUV.PC1.PSTATE;

assign D_MEM = RISC_V3_tb.DUV.DM.D_MEM;

initial
begin
    forever
    begin
        @(posedge SYS_CLOCK);

        $strobe(
            "Time=%4t, PSTATE=%0d, PC=%0d, IR=%h, RF_Q1=%0d, RF_Q2=%0d, ALU_OUT=%0d, ACCUM_R=%0d, DM_ADDR=%0d, DM_OUT=%0d, DM_WR=%0b, DM_IN=%0d",
            $time, PSTATE, PC, IR, RF_Q1, RF_Q2, ALU_OUT, ACCUM_R, DM_ADDR, DM_OUT, DM_WR, DM_IN
        );
    end
end

time run_time = 230ns;

initial
begin
    #run_time;
    $finish;
end

endmodule