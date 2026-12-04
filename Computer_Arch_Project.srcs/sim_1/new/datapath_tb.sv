`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/22/2026 05:04:44 PM
// Design Name: 
// Module Name: datapath_tb
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////




// Testbench for datapath
// control signals are set by hand (no controller) for each instruction
// clk rising edges at 0, 10, 20, ... inputs change at 5, 15, 25, ...

module datapath_tb();

  logic        clk, reset;
  logic        memtoreg, pcsrc, alusrc, regdst, regwrite, jump, zeroext;
  logic [2:0]  alucontrol;
  logic        zero;
  logic [31:0] pc, instr, aluout, writedata, readdata;

  datapath dut(clk, reset, memtoreg, pcsrc, alusrc, regdst, regwrite, jump,
               zeroext, alucontrol, zero, pc, instr, aluout, writedata, readdata);

  // clock
  always
  begin
    clk <= 1; #5; clk <= 0; #5;
  end

  initial
  begin
    reset = 1; instr = 0; readdata = 0;
    memtoreg = 0; pcsrc = 0; alusrc = 0; regdst = 0;
    regwrite = 0; jump = 0; zeroext = 0; alucontrol = 3'b010;
    #5;
    reset = 0;

    // addi $2, $0, 5   -> aluout = 5, write $2
    instr = 32'h20020005; regwrite = 1; alusrc = 1;            #10;

    // addi $3, $0, 12  -> aluout = 12 (c), write $3
    instr = 32'h2003000c;                                      #10;

    // add $4, $2, $3   -> aluout = 17 (11), write $4
    instr = 32'h00432020; regdst = 1; alusrc = 0;              #10;

    // sub $5, $3, $2   -> aluout = 7, write $5
    instr = 32'h00622822; alucontrol = 3'b110;                 #10;

    // sw $5, 4($0)     -> aluout = 4 (address), writedata = 7
    instr = 32'hac050004; regwrite = 0; alusrc = 1;
    alucontrol = 3'b010;                                       #10;

    // lw $6, 8($0)     -> aluout = 8, readdata = 99 (63) goes to $6
    instr = 32'h8c060008; regwrite = 1; regdst = 0;
    memtoreg = 1; readdata = 32'd99;                           #10;

    // beq $2, $2, 2    -> 5 - 5 = 0, zero = 1, pc jumps to 36 (24)
    instr = 32'h10420002; regwrite = 0; alusrc = 0;
    memtoreg = 0; alucontrol = 3'b110; pcsrc = 1;              #10;

    // j 0x11           -> pc jumps to 0x44
    instr = 32'h08000011; pcsrc = 0; jump = 1;                 #10;

    $stop;
  end

endmodule