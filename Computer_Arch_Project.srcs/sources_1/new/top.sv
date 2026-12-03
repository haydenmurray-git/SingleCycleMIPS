`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////
// Nexys A7-100T wrapper for the single-cycle MIPS.
//
//   CPU_RESETN (red button)  reset (active low on the board)
//   SW[15]   0 = free-run, 1 = single-step with BTNC (one clock edge per press)
//   SW[14]   free-run speed: 0 = slow (~2 Hz), 1 = fast (~1 kHz)
//   SW[1:0]  7-segment shows: 00 pc, 01 aluout, 10 writedata, 11 instr
//   LED[0]   memwrite      LED[1] cpu clock      LED[2] reset active
//   LED[15:8] pc[9:2] (instruction word index)
//
// The core runs on a registered "cpu_clk" generated from the 100 MHz clock.
//////////////////////////////////////////////////////////////////////////////
// Top level for simulation (based on HDL Example 7.13, Harris & Harris)
// connects the MIPS processor to instruction and data memory

module top(input  logic        clk, reset,
           output logic [31:0] pc, instr,
           output logic [31:0] aluout, writedata, readdata,
           output logic        memwrite);

  mips        cpu(clk, reset, pc, instr, memwrite, aluout, writedata, readdata);
  instruc_mem imem(pc[7:2], instr);                         // word address = pc / 4
  dmem        dmem0(clk, memwrite, aluout, writedata, readdata);

endmodule
