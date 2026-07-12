`timescale 1ps / 1ps

module RISC_V3_tb;

logic SYS_CLOCK;
logic RST;
logic [31:0] ACCUM_R;

RISC_V3 DUV (
	.SYS_CLOCK(SYS_CLOCK),
	.RST(RST),
	.ACCUM_R(ACCUM_R));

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
time RST_WIDTH = 5ns;

initial
begin
	RST = '0;
	#RST_OFFSET;
	RST = '1;
	#RST_WIDTH;
	RST = '0;
end

logic [2:0] PSTATE;	
logic [3:0] PC;
logic [3:0] next_PC;

logic [31:0] PM_OUT;
logic [31:0] IR;  

logic [3:0] INST_TYPE;
logic [3:0] OPCODE;
logic [3:0] BRANCH_DIR;

logic [31:0] ALU_OUT; 
logic signed [31:0] ALU_OUT_SIGNED;

logic signed [31:0] BR_OFFSET;
logic signed [31:0] BRANCH_TARGET;
logic BR_TAKEN;

logic [31:0] R1;
logic [31:0] R2;
logic [31:0] R3;

logic [31:0] D3;
logic [31:0] D5;
logic [31:0] D7;
logic [31:0] D15;

assign PM_OUT  	= RISC_V3_tb.DUV.PM_OUT;	
assign PC      	= RISC_V3_tb.DUV.PC;

assign PSTATE 	= RISC_V3_tb.DUV.PC1.PSTATE;
assign next_PC 	= RISC_V3_tb.DUV.PC1.next_PC;
assign IR 	= RISC_V3_tb.DUV.PC1.IR;

assign INST_TYPE 	= RISC_V3_tb.DUV.PC1.INST_TYPE;
assign OPCODE 		= RISC_V3_tb.DUV.PC1.OPCODE;
assign BRANCH_DIR 	= RISC_V3_tb.DUV.PC1.BRANCH_DIR;

assign ALU_OUT 	= RISC_V3_tb.DUV.PC1.ALU_OUT;
assign ALU_OUT_SIGNED = $signed(ALU_OUT);

assign BR_OFFSET 	= RISC_V3_tb.DUV.PC1.BR_OFFSET;
assign BRANCH_TARGET 	= RISC_V3_tb.DUV.PC1.PC_BRANCH_TARGET;
assign BR_TAKEN 	= RISC_V3_tb.DUV.PC1.BR_TAKEN;

assign R1 = RISC_V3_tb.DUV.PC1.RF[1];
assign R2 = RISC_V3_tb.DUV.PC1.RF[2];
assign R3 = RISC_V3_tb.DUV.PC1.RF[3];

assign D3  = RISC_V3_tb.DUV.DM.D_MEM[3];
assign D5  = RISC_V3_tb.DUV.DM.D_MEM[5];
assign D7  = RISC_V3_tb.DUV.DM.D_MEM[7];
assign D15 = RISC_V3_tb.DUV.DM.D_MEM[15];

initial
begin
    forever
    begin
        @(posedge SYS_CLOCK);
        $strobe("Time=%4t, PSTATE=%0d, PC=%0d, next_PC=%0d, PM_OUT=%h, IR=%h, TYPE=%0d, OPCODE=%0d, BR_DIR=%0d, ALU_OUT=%0d, BR_OFFSET=%0d, BR_TARGET=%0d, BR_TAKEN=%0b, R1=%0d, R2=%0d, R3=%0d, D15=%0d, D7=%0d, D5=%0d, D3=%0d",
                $time, PSTATE, PC, next_PC, PM_OUT, IR, INST_TYPE, OPCODE, BRANCH_DIR, ALU_OUT_SIGNED, BR_OFFSET, BRANCH_TARGET, BR_TAKEN, R1, R2, R3, D15, D7, D5, D3);
    end
end

time run_time = 360ns;

initial
begin
	#run_time;

	if (D3 == 32'd2)
		$display("PASS: D3 = %0d, D15 = %0d, D7 = %0d, D5 = %0d", D3, D15, D7, D5);
	else
		$display("FAIL: Expected D3 = 2, Found D3 = %0d", D3);

	$finish;
end

endmodule