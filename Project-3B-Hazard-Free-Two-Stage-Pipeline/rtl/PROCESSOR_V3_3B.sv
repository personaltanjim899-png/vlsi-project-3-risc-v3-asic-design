`timescale 1ps / 1ps
module PROCESSOR_V3_3B 
(
    input  logic        SYS_CLOCK,
    input  logic        RST,
    input  logic [31:0] PM_OUT,
    input  logic [31:0] DM_OUT,
    output logic [31:0] DM_IN,
    output logic [3:0]  PC,
    output logic [3:0]  DM_ADDR,
    output logic        DM_WR,
    output logic [31:0] ACCUM_R
);

localparam logic [31:0] NOP = 32'hF0000000;

logic [31:0] ALU_OUT;
logic [3:0]  next_PC;
logic [3:0]  RF_RD_ADDR1, RF_RD_ADDR2, RF_WR_ADDR;
logic [3:0]  INST_TYPE, OPCODE, BRANCH_DIR;
logic [31:0] RF_Q1, RF_Q2, RF_QD, IMM_DATA;
logic [31:0] RF_IN;
logic        RF_WR;

logic [31:0] IR1, IR2;
logic [31:0] next_IR1, next_IR2;

logic [31:0] RF [15:0];

logic [2:0] PSTATE, NSTATE;

logic [3:0] IR2_INST_TYPE;
logic [3:0] IR2_RF_WR_ADDR;
logic       IR2_WRITES_RF;

logic       FWD_A;
logic       FWD_B;
logic       FWD_D;

logic [31:0] OP_A;
logic [31:0] OP_B;
logic [31:0] STORE_DATA;

logic [31:0] ACCUM_IN;
logic        ACCUM_WR;

logic [3:0]  PC_IR1;
logic [3:0]  next_PC_IR1;

integer i;

assign INST_TYPE   = IR1[31:28];
assign OPCODE      = IR1[27:24];
assign RF_WR_ADDR  = IR1[23:20];
assign RF_RD_ADDR1 = IR1[19:16];
assign RF_RD_ADDR2 = IR1[15:12];
assign BRANCH_DIR  = IR1[11:8];
assign IMM_DATA    = {{24{1'b0}}, IR1[7:0]};

assign IR2_INST_TYPE  = IR2[31:28];
assign IR2_RF_WR_ADDR = IR2[23:20];

assign RF_Q1 = RF[RF_RD_ADDR1];
assign RF_Q2 = RF[RF_RD_ADDR2];
assign RF_QD = RF[RF_WR_ADDR];

assign IR2_WRITES_RF = (IR2_INST_TYPE == 4'd0) ||
                       (IR2_INST_TYPE == 4'd1) ||
                       (IR2_INST_TYPE == 4'd2);

assign FWD_A = IR2_WRITES_RF && (RF_RD_ADDR1 == IR2_RF_WR_ADDR);
assign FWD_B = IR2_WRITES_RF && (RF_RD_ADDR2 == IR2_RF_WR_ADDR);
assign FWD_D = IR2_WRITES_RF && (INST_TYPE == 4'd3) && (RF_WR_ADDR == IR2_RF_WR_ADDR);

assign OP_A       = FWD_A ? ACCUM_R : RF_Q1;
assign OP_B       = FWD_B ? ACCUM_R : RF_Q2;
assign STORE_DATA = FWD_D ? ACCUM_R : RF_QD;

always_comb
begin
    NSTATE = PSTATE;

    case (PSTATE)
        3'd0: NSTATE = 3'd1;
        3'd1: NSTATE = 3'd2;
        3'd2: NSTATE = 3'd2;
        default: NSTATE = 3'd0;
    endcase

    ALU_OUT     = 32'd0;
    RF_IN       = 32'd0;
    RF_WR       = 1'b0;
    DM_WR       = 1'b0;
    DM_IN       = 32'd0;
    DM_ADDR     = 4'd0;
    ACCUM_IN    = ACCUM_R;
    ACCUM_WR    = 1'b0;

    next_PC     = PC;
    next_PC_IR1 = PC_IR1;
    next_IR1    = IR1;
    next_IR2    = IR2;

    case (PSTATE)

        3'd0:
        begin
            next_PC     = 4'd0;
            next_PC_IR1 = 4'd0;
            next_IR1    = NOP;
            next_IR2    = NOP;
        end

        3'd1:
        begin
            next_IR1    = PM_OUT;
            next_IR2    = NOP;
            next_PC_IR1 = PC;
            next_PC     = PC + 4'd1;
        end

        3'd2:
        begin
            next_IR2    = IR1;
            next_IR1    = PM_OUT;
            next_PC_IR1 = PC;
            next_PC     = PC + 4'd1;

            case (INST_TYPE)

                4'd0:
                begin
                    RF_WR = 1'b1;

                    case (OPCODE)
                        4'd0:  ALU_OUT = OP_A + OP_B;
                        4'd1:  ALU_OUT = OP_A - OP_B;
                        4'd2:  ALU_OUT = OP_B + 32'd1;
                        4'd3:  ALU_OUT = OP_B - 32'd1;
                        4'd4:  ALU_OUT = 32'd0;
                        4'd5:  ALU_OUT = ~OP_B;
                        4'd6:  ALU_OUT = {{16{1'b0}}, OP_B[15:0]};
                        4'd7:  ALU_OUT = OP_B;
                        4'd8:  ALU_OUT = OP_A & OP_B;
                        4'd9:  ALU_OUT = OP_A | OP_B;
                        4'd10: ALU_OUT = OP_A ^ OP_B;
                        4'd11: ALU_OUT = ~(OP_A & OP_B);
                        4'd12: ALU_OUT = ~(OP_A | OP_B);
                        4'd13: ALU_OUT = ~(OP_A ^ OP_B);
                        4'd14: ALU_OUT = OP_A << 1;
                        4'd15: ALU_OUT = OP_A >> 1;
                        default: ALU_OUT = 32'd0;
                    endcase

                    RF_IN    = ALU_OUT;
                    ACCUM_IN = ALU_OUT;
                    ACCUM_WR = 1'b1;
                end

                4'd1:
                begin
                    RF_WR = 1'b1;

                    case (OPCODE)
                        4'd0:  ALU_OUT = OP_A + IMM_DATA;
                        4'd1:  ALU_OUT = OP_A - IMM_DATA;
                        4'd2:  ALU_OUT = IMM_DATA + 32'd1;
                        4'd3:  ALU_OUT = IMM_DATA - 32'd1;
                        4'd4:  ALU_OUT = 32'd0;
                        4'd5:  ALU_OUT = ~IMM_DATA;
                        4'd6:  ALU_OUT = {{16{1'b0}}, IMM_DATA[15:0]};
                        4'd7:  ALU_OUT = IMM_DATA;
                        4'd8:  ALU_OUT = OP_A & IMM_DATA;
                        4'd9:  ALU_OUT = OP_A | IMM_DATA;
                        4'd10: ALU_OUT = OP_A ^ IMM_DATA;
                        4'd11: ALU_OUT = ~(OP_A & IMM_DATA);
                        4'd12: ALU_OUT = ~(OP_A | IMM_DATA);
                        4'd13: ALU_OUT = ~(OP_A ^ IMM_DATA);
                        4'd14: ALU_OUT = OP_A << 1;
                        4'd15: ALU_OUT = OP_A >> 1;
                        default: ALU_OUT = 32'd0;
                    endcase

                    RF_IN    = ALU_OUT;
                    ACCUM_IN = ALU_OUT;
                    ACCUM_WR = 1'b1;
                end

                4'd2:
                begin
                    ALU_OUT  = OP_A + OP_B;
                    DM_ADDR  = ALU_OUT[3:0];

                    RF_IN    = DM_OUT;
                    RF_WR    = 1'b1;

                    ACCUM_IN = DM_OUT;
                    ACCUM_WR = 1'b1;
                end

                4'd3:
                begin
                    ALU_OUT = OP_A + OP_B;
                    DM_ADDR = ALU_OUT[3:0];

                    DM_IN   = STORE_DATA;
                    DM_WR   = 1'b1;
                end

                4'd4:
                begin
                    case (OPCODE)
                        4'd0:
                        begin
                            if (BRANCH_DIR == 4'd0)
                                next_PC = PC_IR1 + IMM_DATA[3:0];
                            else
                                next_PC = PC_IR1 - IMM_DATA[3:0];

                            next_IR1 = NOP;
                        end

                        4'd1:
                        begin
                            if (OP_A == OP_B)
                            begin
                                if (BRANCH_DIR == 4'd0)
                                    next_PC = PC_IR1 + IMM_DATA[3:0];
                                else
                                    next_PC = PC_IR1 - IMM_DATA[3:0];

                                next_IR1 = NOP;
                            end
                        end

                        4'd2:
                        begin
                            if (OP_A != OP_B)
                            begin
                                if (BRANCH_DIR == 4'd0)
                                    next_PC = PC_IR1 + IMM_DATA[3:0];
                                else
                                    next_PC = PC_IR1 - IMM_DATA[3:0];

                                next_IR1 = NOP;
                            end
                        end

                        default:
                        begin
                            next_PC = next_PC;
                        end
                    endcase
                end

                default:
                begin
                    ALU_OUT  = 32'd0;
                    RF_IN    = 32'd0;
                    RF_WR    = 1'b0;
                    DM_WR    = 1'b0;
                    ACCUM_WR = 1'b0;
                end

            endcase
        end

        default:
        begin
            next_PC  = 4'd0;
            next_IR1 = NOP;
            next_IR2 = NOP;
        end

    endcase
end

always_ff @(posedge SYS_CLOCK)
begin
    if (RST)
    begin
        PSTATE   <= 3'd0;
        PC       <= 4'd0;
        PC_IR1   <= 4'd0;
        IR1      <= NOP;
        IR2      <= NOP;
        ACCUM_R  <= 32'd0;

        for (i = 0; i < 16; i = i + 1)
            RF[i] <= i;
    end
    else
    begin
        PSTATE <= NSTATE;
        PC     <= next_PC;
        PC_IR1 <= next_PC_IR1;
        IR1    <= next_IR1;
        IR2    <= next_IR2;

        if (ACCUM_WR)
            ACCUM_R <= ACCUM_IN;

        if (RF_WR)
            RF[RF_WR_ADDR] <= RF_IN;
    end
end

endmodule