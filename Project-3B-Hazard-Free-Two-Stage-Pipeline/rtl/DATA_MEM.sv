`timescale 1ps / 1ps
module DATA_MEM (
    input  logic        SYS_CLOCK,
    input  logic        RST,
    input  logic        DM_WR,
    input  logic [3:0]  DM_ADDR,
    input  logic [31:0] DM_IN,
    output logic [31:0] DM_OUT
);

    logic [31:0] D_MEM [0:15];
    integer i;

    always_ff @(posedge SYS_CLOCK) begin
        if (RST) begin
            for (i = 0; i < 16; i = i + 1) begin
                D_MEM[i] <= i;
            end
        end
        else begin
            if (DM_WR) begin
                D_MEM[DM_ADDR] <= DM_IN;
            end
        end
    end

    assign DM_OUT = D_MEM[DM_ADDR];

endmodule