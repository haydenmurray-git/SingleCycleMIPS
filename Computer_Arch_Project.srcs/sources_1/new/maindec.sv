// Main decoder: opcode -> datapath control signals.
// Supported: R-type, lw, sw, beq, bne, addi, andi, ori, subi, j
// aluop: 000 add, 001 sub, 010 R-type (use funct), 011 and, 100 or
// zeroext: 1 = ALU immediate is zero-extended (andi/ori)
// subi has no standard MIPS opcode; this design uses 6'b011000 for it.
module maindec(
    input  logic [5:0] op,
    output logic       memtoreg, memwrite,
    output logic       branch, bne, alusrc,
    output logic       regdst, regwrite,
    output logic       jump, zeroext,
    output logic [2:0] aluop
);
    logic [11:0] controls;

    assign {regwrite, regdst, alusrc, branch, bne, memwrite,
            memtoreg, jump, zeroext, aluop} = controls;

    always_comb begin
        case (op)
            6'b000000: controls = 12'b1_1_0_0_0_0_0_0_0_010; // R-type
            6'b100011: controls = 12'b1_0_1_0_0_0_1_0_0_000; // lw
            6'b101011: controls = 12'b0_0_1_0_0_1_0_0_0_000; // sw
            6'b000100: controls = 12'b0_0_0_1_0_0_0_0_0_001; // beq
            6'b000101: controls = 12'b0_0_0_0_1_0_0_0_0_001; // bne
            6'b001000: controls = 12'b1_0_1_0_0_0_0_0_0_000; // addi
            6'b001100: controls = 12'b1_0_1_0_0_0_0_0_1_011; // andi
            6'b001101: controls = 12'b1_0_1_0_0_0_0_0_1_100; // ori
            6'b011000: controls = 12'b1_0_1_0_0_0_0_0_0_001; // subi
            6'b000010: controls = 12'b0_0_0_0_0_0_0_1_0_000; // j
            default:   controls = 12'b0;                      // unknown op: nop
        endcase
    end
endmodule
