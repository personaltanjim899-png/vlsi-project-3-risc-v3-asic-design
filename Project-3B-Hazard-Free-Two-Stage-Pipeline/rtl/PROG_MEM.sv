`timescale 1ps / 1ps
module PROG_MEM 
(
    input  logic [3:0]  PC,
    output logic [31:0] PM_OUT
);

always_comb
begin
    case (PC)
        4'd0:  PM_OUT = 32'h201F0000;
        4'd1:  PM_OUT = 32'h20270000;
        4'd2:  PM_OUT = 32'h17300000;
        4'd3:  PM_OUT = 32'h01112000;
        4'd4:  PM_OUT = 32'h10330001;
        4'd5:  PM_OUT = 32'h01112000;
        4'd6:  PM_OUT = 32'h10330001;
        4'd7:  PM_OUT = 32'h17400003;
        4'd8:  PM_OUT = 32'h30340000;
        4'd9:  PM_OUT = 32'hF0000000;
        4'd10: PM_OUT = 32'hF0000000;
        4'd11: PM_OUT = 32'hF0000000;
        4'd12: PM_OUT = 32'hF0000000;
        4'd13: PM_OUT = 32'hF0000000;
        4'd14: PM_OUT = 32'hF0000000;
        4'd15: PM_OUT = 32'hF0000000;
        default: PM_OUT = 32'hF0000000;
    endcase
end

endmodule