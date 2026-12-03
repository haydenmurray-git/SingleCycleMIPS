// Control unit for the single-cycle MIPS (op = instr[31:26], funct = instr[5:0]).
module controller(
    input  logic [5:0] op, funct,
    input  logic       zero,
    output logic       memtoreg, memwrite,
    output logic       pcsrc, alusrc,
    output logic       regdst, regwrite,
    output logic       jump, zeroext,
    output logic [2:0] alucontrol
);
    logic [2:0] aluop;
    logic       branch, bne;

    maindec md(op, memtoreg, memwrite, branch, bne, alusrc,
               regdst, regwrite, jump, zeroext, aluop);
    aludec  ad(funct, aluop, alucontrol);

    // beq takes the branch when zero; bne takes it when not zero
    assign pcsrc = (branch & zero) | (bne & ~zero);
endmodule
