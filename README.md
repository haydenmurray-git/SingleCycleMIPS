# Single-Cycle MIPS Processor (SystemVerilog, Nexys A7-100T)

A 32-bit, single-cycle MIPS processor written in SystemVerilog, simulated in Vivado, and run on a Digilent Nexys A7-100T FPGA (Artix-7). Built for ECE 4805 Computer Architecture at High Point University by Hayden Murray and Colby Ferrell. The design follows the single-cycle processor in Harris & Harris, *Digital Design and Computer Architecture*.

## What it does

The processor runs 14 instructions, and every instruction finishes in one clock cycle: fetch, decode, execute, memory access, and write-back all happen before the next rising edge.

| Type | Instructions |
| --- | --- |
| R-type | `add`, `sub`, `and`, `or`, `slt` |
| I-type | `lw`, `sw`, `beq`, `bne`, `addi`, `andi`, `ori`, `subi` |
| J-type | `j` |

`subi` is not part of standard MIPS. This design assigns it an unused opcode (`011000`). `andi` and `ori` zero-extend their immediate; the other I-type instructions sign-extend it. An unrecognized opcode decodes to all-zero control signals, so the processor treats it as a no-op.

## Architecture

The design is split into a control path and a datapath, wrapped by the `mips` module. Instruction memory and data memory sit outside the core so the same `mips` module runs in simulation and on the board.

| Module | File | What it does |
| --- | --- | --- |
| `mips` | `mips.sv` | Connects the controller and datapath |
| `controller` | `controller.sv` | Combines the decoders and computes the branch select (`beq` and `bne`) |
| `maindec` | `maindec.sv` | Decodes the opcode into the control signals |
| `aludec` | `aludec.sv` | Decodes `aluop` and `funct` into the ALU control code |
| `datapath` | `datapath.sv` | Wires the PC, adders, muxes, register file, sign extender, and ALU |
| `regfile` | `regfile.sv` | 32 x 32-bit registers, two combinational read ports, one clocked write port, register 0 reads as 0 |
| `alu`, `signext` | `ALU_SignExt.sv` | ALU and immediate extension |
| `adder`, `sl2`, `mux2`, `flopr` | `blocks.sv` | Adder, shift-left-2, 2-to-1 mux, resettable register (used for the PC) |
| `instruc_mem` | `instruc_mem.sv` | 64-word instruction ROM loaded from `memfile.mem` |
| `dmem` | `dmem.sv` | 64 x 32-bit data memory, clocked write, combinational read |
| `top` | `top.sv` | Connects the core to the instruction and data memories (simulation top) |
| `nexys_top`, `debounce`, `sevenseg_driver` | `nexys_top.sv` | Nexys A7 board wrapper: clock divider, single-step button, seven-segment display, LEDs |

## Repository layout

```
Computer_Arch_Project.xpr          Vivado project
Computer_Arch_Project.srcs/
  sources_1/new/                   Design sources (.sv)
  sim_1/new/                       Testbenches and memfile.mem
  constrs_1/new/Nexys-A7-100T.xdc  Pin constraints for the Nexys A7-100T
```

## Simulation and testing

Open `Computer_Arch_Project.xpr` in Vivado and run a behavioral simulation. The testbenches are self-checking: each one prints a pass or fail message, so results do not depend on reading a waveform.

| Testbench | What it checks |
| --- | --- |
| `regfile_tb` | Two-port reads, a write with write-enable low is ignored, register 0 reads as 0 |
| `dmem_tb` | Word stores and reads, and a write with write-enable low is ignored |
| `ALU_SignExt_tb`, `blocks_tb`, `instruc_mem_tb` | Individual modules |
| `controller_tb` | Each instruction type produces the expected control and ALU control signals |
| `datapath_tb`, `mips_tb` | The datapath and the full core |
| `top_tb` | The full processor running the sample program in `memfile.mem`; passes if the value 7 is written to byte address 84 |

The sample program exercises arithmetic, logic, comparison, a taken branch, a not-taken branch, loads, stores, and a jump. The simulation clock has a 10 ns period, so each instruction takes one clock period.

## Running on the Nexys A7-100T

The 100 MHz board clock is too fast to watch, so the board wrapper (`nexys_top.sv`) generates a slower CPU clock and shows the processor state on the seven-segment display.

| Control | Function |
| --- | --- |
| `CPU_RESETN` (red button) | Reset |
| `SW[15]` | 0 = free-run, 1 = single-step with the center button (one clock edge per press) |
| `SW[14]` | Free-run speed: 0 = about 2 Hz, 1 = about 1 kHz |
| `SW[1:0]` | Display shows: `00` PC, `01` ALU output, `10` data written to memory, `11` current instruction |
| `LED[0]` / `LED[1]` / `LED[2]` | Memory write / CPU clock / reset active |
| `LED[15:8]` | Instruction word index (`pc[9:2]`) |

The wrapper was demonstrated on the board during the course. It was restored to the repository after the team's final simulation-only `top` replaced it, and its self-checking testbench (`nexys_top_tb.sv`) passes against the current core in simulation. It has not been re-run on hardware since the restore.

To build: add the sources and constraints to a Vivado project targeting the Nexys A7-100T (XC7A100T), set `nexys_top` as the top module, then run synthesis, implementation, and bitstream generation, and program the board.

## Who built what

| Team member | Modules |
| --- | --- |
| Hayden Murray | Data memory, controller, main decoder, ALU decoder, adders, datapath |
| Colby Ferrell | Register file, ALU with sign extension, instruction memory, PC register, multiplexers |

## References

- S. Harris and D. Harris, *Digital Design and Computer Architecture*. The register file and data memory follow the textbook's HDL examples.
- Digilent Nexys A7-100T master constraints file (pin assignments).
