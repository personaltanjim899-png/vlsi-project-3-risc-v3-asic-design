`timescale 1ps / 1ps

module PROG_MEM 
(input logic [3:0] PC,
output logic [31:0] PM_OUT);

logic [31:0] P_MEM [0:15];

initial
begin
    $readmemh("rtl/program_branch.hex", P_MEM);
end

assign PM_OUT = P_MEM[PC];

endmodule