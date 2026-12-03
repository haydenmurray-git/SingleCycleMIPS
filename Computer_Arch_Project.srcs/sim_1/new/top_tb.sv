`timescale 1ns / 1ps

// Full processor testbench (based on HDL Example 7.12, Harris & Harris)
// runs memfile.dat, passes if 7 gets written to address 84
// signals are declared in waveform order: fetch, control, ALU, memory, write back

module top_tb();

  logic        clk, reset;
  logic [31:0] pc, instr;                  // fetch
  logic [2:0]  alucontrol;                 // control
  logic        regwrite, alusrc, memwrite, pcsrc, jump;
  logic [31:0] srca, srcb, aluout;         // ALU
  logic [31:0] writedata, readdata;        // data memory
  logic [31:0] result;                     // write back

  top dut(clk, reset, pc, instr, aluout, writedata, readdata, memwrite);

  // pull internal signals up so they show in the waveform automatically
  assign alucontrol = dut.cpu.dp.alucontrol;
  assign regwrite   = dut.cpu.dp.regwrite;
  assign alusrc     = dut.cpu.dp.alusrc;
  assign pcsrc      = dut.cpu.dp.pcsrc;
  assign jump       = dut.cpu.dp.jump;
  assign srca       = dut.cpu.dp.srca;
  assign srcb       = dut.cpu.dp.srcb;
  assign result     = dut.cpu.dp.result;

  // clock, 10 ns period
  always
  begin
    clk <= 1; #5; clk <= 0; #5;
  end

  // reset for the first 2 clock cycles
  initial
  begin
    reset <= 1; #22;
    reset <= 0;
  end

  // check every memory write
  always @(negedge clk)
  begin
    if (memwrite)
    begin
      if (aluout === 84 & writedata === 7)
      begin
        $display("Simulation succeeded");
        $stop;
      end
      else if (aluout !== 80)
      begin
        $display("Simulation failed");
        $stop;
      end
    end
  end

endmodule