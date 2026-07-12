`timescale 1ps / 1ps

module RISC_V3_3B_tb;

logic SYS_CLOCK;
logic RST;
logic [31:0] ACCUM_R;

RISC_V3_3B DUV (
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
        #(CLK_PERIOD/2);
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
logic [31:0] DM_OUT;
logic [31:0] DM_IN;

logic [3:0]  DM_ADDR;
logic        DM_WR;

logic [31:0] IR1;
logic [31:0] IR2;

logic [3:0] INST_TYPE;
logic [3:0] OPCODE;

logic [3:0] RF_WR_ADDR;
logic [3:0] RF_RD_ADDR1;
logic [3:0] RF_RD_ADDR2;

logic [31:0] RF_Q1;
logic [31:0] RF_Q2;
logic [31:0] RF_QD;

logic [31:0] IMM_DATA;

logic [31:0] OP_A;
logic [31:0] OP_B;

logic [31:0] STORE_DATA;

logic [31:0] ALU_OUT;

logic [31:0] RF_IN;
logic RF_WR;

logic [31:0] D_MEM3;
logic [31:0] D_MEM5;
logic [31:0] D_MEM7;
logic [31:0] D_MEM15;


assign PM_OUT  = DUV.PM_OUT;

assign DM_OUT  = DUV.DM_OUT;
assign DM_IN   = DUV.DM_IN;

assign PC      = DUV.PC;

assign DM_ADDR = DUV.DM_ADDR;
assign DM_WR   = DUV.DM_WR;

assign PSTATE = DUV.PC1.PSTATE;

assign IR1 = DUV.PC1.IR1;
assign IR2 = DUV.PC1.IR2;

assign INST_TYPE   = DUV.PC1.INST_TYPE;
assign OPCODE      = DUV.PC1.OPCODE;

assign RF_WR_ADDR  = DUV.PC1.RF_WR_ADDR;
assign RF_RD_ADDR1 = DUV.PC1.RF_RD_ADDR1;
assign RF_RD_ADDR2 = DUV.PC1.RF_RD_ADDR2;

assign RF_Q1 = DUV.PC1.RF_Q1;
assign RF_Q2 = DUV.PC1.RF_Q2;
assign RF_QD = DUV.PC1.RF_QD;

assign IMM_DATA = DUV.PC1.IMM_DATA;

assign OP_A = DUV.PC1.OP_A;
assign OP_B = DUV.PC1.OP_B;

assign STORE_DATA = DUV.PC1.STORE_DATA;

assign ALU_OUT = DUV.PC1.ALU_OUT;

assign RF_IN = DUV.PC1.RF_IN;
assign RF_WR = DUV.PC1.RF_WR;

assign D_MEM3  = DUV.DM.D_MEM[3];
assign D_MEM5  = DUV.DM.D_MEM[5];
assign D_MEM7  = DUV.DM.D_MEM[7];
assign D_MEM15 = DUV.DM.D_MEM[15];


initial
begin
    forever
    begin
        @(posedge SYS_CLOCK);

        $strobe("Time=%4t, PSTATE=%0d, PC=%0d, PM_OUT=%h, IR1=%h, IR2=%h, INST_TYPE=%0d, OPCODE=%0d, RF_WR_ADDR=%0d, RF_RD_ADDR1=%0d, RF_RD_ADDR2=%0d, RF_Q1=%0d, RF_Q2=%0d, OP_A=%0d, OP_B=%0d, STORE_DATA=%0d, ALU_OUT=%0d, RF_WR=%0b, RF_IN=%0d, ACCUM_R=%0d, DM_ADDR=%0d, DM_OUT=%0d, DM_WR=%0b, DM_IN=%0d, D_MEM3=%0d, D_MEM5=%0d, D_MEM7=%0d, D_MEM15=%0d",
        $time,
        PSTATE,
        PC,
        PM_OUT,
        IR1,
        IR2,
        INST_TYPE,
        OPCODE,
        RF_WR_ADDR,
        RF_RD_ADDR1,
        RF_RD_ADDR2,
        RF_Q1,
        RF_Q2,
        OP_A,
        OP_B,
        STORE_DATA,
        ALU_OUT,
        RF_WR,
        RF_IN,
        ACCUM_R,
        DM_ADDR,
        DM_OUT,
        DM_WR,
        DM_IN,
        D_MEM3,
        D_MEM5,
        D_MEM7,
        D_MEM15
        );
    end
end


time run_time = 120ns;

initial
begin
    #run_time;
    $finish;
end

endmodule