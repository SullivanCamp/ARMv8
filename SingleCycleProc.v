`timescale 1ns/1ps
`default_nettype none



// Top-level Single Cycle Processor
module SingleCycleProc(
    input              reset,    // Active High
    input      [63:0]  startpc,
    output reg [63:0]  currentpc,
    output     [63:0]  MemtoRegOut, // attach to MemtoReg mux output
    input              CLK
);



  // ==== Next PC connections ====
  wire [63:0] nextpc;



  // ==== Instruction Memory ====
  wire [31:0] instruction;



  // ==== Instruction fields ====
  wire [4:0] rd   = instruction[4:0];      // Rd / Rt
  wire [4:0] rn_f = instruction[9:5];      // Rn
  wire [4:0] rm_f = instruction[20:16];    // Rm
  wire [10:0] opcode = instruction[31:21];



  // ==== Control wires ====
  wire Reg2Loc;
  wire ALUSrc;
  wire MemtoReg;
  wire RegWrite;
  wire MemRead;
  wire MemWrite;
  wire Branch;
  wire Uncondbranch;
  wire [3:0] ALUOp;
  wire [1:0] SignOp;



  // ==== Register File ====
  wire [63:0] regoutA;
  wire [63:0] regoutB;



  // Read addresses (RB is muxed by Reg2Loc:  Rt for STUR/CBZ, otherwise Rm)
  wire [4:0] RA = rn_f;
  wire [4:0] RB = (Reg2Loc) ? rd : rm_f;
  wire [4:0] RW = rd;



  // ==== ALU ====
  wire [63:0] alu_srcB;    // post-ALUSrc mux
  wire [63:0] aluout;
  wire        zero;



  // ==== Sign Extender ====
  wire [63:0] extimm;



  // ==== Data Memory ====
  wire [63:0] readdata;



  // ==== PC update ====
  always @(posedge CLK) begin
    if (reset)
      currentpc <= #3 startpc;
    else
      currentpc <= #3 nextpc;
  end



  // ==== Instruction Memory ====
  InstructionMemory imem (
    .Data(instruction),
    .Address(currentpc)
  );



  // ==== Control ====
  // NOTE: the provided file names the module SC_Control
  SC_Control control_unit (
    .Reg2Loc(Reg2Loc),
    .ALUSrc(ALUSrc),
    .MemtoReg(MemtoReg),
    .RegWrite(RegWrite),
    .MemRead(MemRead),
    .MemWrite(MemWrite),
    .Branch(Branch),
    .Uncondbranch(Uncondbranch),
    .ALUOp(ALUOp),
    .SignOp(SignOp),
    .opcode(opcode)
  );



  // ==== Register File ====
  RegisterFile RF (
    .BusA(regoutA),
    .BusB(regoutB),
    .BusW(MemtoRegOut),  // write-back result
    .RA(RA),
    .RB(RB),
    .RW(RW),
    .RegWr(RegWrite),
    .Clk(CLK)
  );



  // ==== Immediate Generation ====
  SignExtender SExt (
    .SignExOut(extimm),
    .Instruction(instruction[25:0]),
    .SignOp(SignOp)
  );



  // ==== ALUSrc Mux ====
  assign alu_srcB = (ALUSrc) ? extimm : regoutB;



  // ==== ALU ====
  ALU alu (
    .BusW(aluout),
    .BusA(regoutA),
    .BusB(alu_srcB),
    .ALUCtrl(ALUOp),
    .Zero(zero)
  );



  // ==== Data Memory ====
  DataMemory dmem (
    .ReadData(readdata),
    .Address(aluout),
    .WriteData(regoutB),
    .MemoryRead(MemRead),
    .MemoryWrite(MemWrite),
    .Clock(CLK)
  );



  // ==== MemtoReg Mux + external tap ====
  assign MemtoRegOut = (MemtoReg) ? readdata : aluout;



  // ==== Next PC Logic ====
  NextPClogic pclogic (
    .NextPC(nextpc),
    .CurrentPC(currentpc),
    .SignExtImm64(extimm), // already shifted for CB/B by SExt
    .Branch(Branch),
    .ALUZero(zero),
    .Uncondbranch(Uncondbranch)
  );

  // Debug: Print register values and control signals
always @(posedge CLK) begin
    $display("PC=%h Instr=%h", currentpc, instruction);
    $display("  RegFile: X9=%h X10=%h X11=%h X12=%h X13=%h", 
             RF.registers[9], RF.registers[10], RF.registers[11], 
             RF.registers[12], RF.registers[13]);
    $display("  ALU: A=%h B=%h Out=%h Zero=%b", regoutA, alu_srcB, aluout, zero);
    $display("  Control: RegWrite=%b MemRead=%b MemWrite=%b ALUOp=%b", 
             RegWrite, MemRead, MemWrite, ALUOp);
    $display("");
end


endmodule



`default_nettype wire



