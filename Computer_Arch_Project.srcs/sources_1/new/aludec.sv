// ALU decoder: aluop (from maindec) + funct -> 3-bit ALU control.
// alucontrol: 000 AND, 001 OR, 010 ADD, 110 SUB, 111 SLT
module aludec(
    input  logic [5:0] funct,
    input  logic [2:0] aluop,
    output logic [2:0] alucontrol
);
    always_comb begin
        case (aluop)
            3'b000:  alucontrol = 3'b010; // add (lw/sw/addi)
            3'b001:  alucontrol = 3'b110; // sub (beq/bne/subi)
            3'b011:  alucontrol = 3'b000; // and (andi)
            3'b100:  alucontrol = 3'b001; // or  (ori)
            default: begin                // R-type: decode funct
                case (funct)
                    6'b100000: alucontrol = 3'b010; // add
                    6'b100010: alucontrol = 3'b110; // sub
                    6'b100100: alucontrol = 3'b000; // and
                    6'b100101: alucontrol = 3'b001; // or
                    6'b101010: alucontrol = 3'b111; // slt
                    default:   alucontrol = 3'b010; // unknown funct: add
                endcase
            end
        endcase
    end
endmodule
