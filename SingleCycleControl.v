`timescale 1ns / 1ps
`default_nettype none

//-------------------------------------------------------------
// SC_Control.v
// Single-Cycle Processor Control Unit
//-------------------------------------------------------------
// Decodes 11-bit opcodes and produces control signals for the
// datapath, including the SignOp field for the SignExtender.
//
// SignOp encoding:
//  2'b00 = I-type (ADDI, SUBI)          → 12-bit immediate
//  2'b01 = B/CB-type (B, CBZ)           → 19 or 26-bit branch offset
//  2'b10 = D-type (LDUR, STUR)          → 9-bit data offset
//  2'b11 = MOVZ/MOVK or special purpose
//-------------------------------------------------------------

// Opcode definitions
`define OPCODE_ANDREG 11'b10001010000
`define OPCODE_ORRREG 11'b10101010000
`define OPCODE_ADDREG 11'b10001011000
`define OPCODE_SUBREG 11'b11001011000

`define OPCODE_ADDIMM 11'b1001000100?    // I-type
`define OPCODE_SUBIMM 11'b1101000100?    // I-type
`define OPCODE_MOVZ   11'b110100101??    // MOVZ (special)
`define OPCODE_B      11'b000101?????    // B-type (unconditional branch)
`define OPCODE_CBZ    11'b10110100???    // CB-type (conditional branch)
`define OPCODE_LDUR   11'b11111000010    // D-type (load)
`define OPCODE_STUR   11'b11111000000    // D-type (store)

//-------------------------------------------------------------
// Module Definition
//-------------------------------------------------------------
module SC_Control(
    output reg       Reg2Loc,
    output reg       ALUSrc,
    output reg       MemtoReg,
    output reg       RegWrite,
    output reg       MemRead,
    output reg       MemWrite,
    output reg       Branch,
    output reg       Uncondbranch,
    output reg [3:0] ALUOp,
    output reg [1:0] SignOp,
    input      [10:0] opcode
);

    //---------------------------------------------------------
    // Combinational control logic
    //---------------------------------------------------------
    always @(*) begin
        // Default values (safe defaults)
        Reg2Loc      = 1'b0;
        ALUSrc       = 1'b0;
        MemtoReg     = 1'b0;
        RegWrite     = 1'b0;
        MemRead      = 1'b0;
        MemWrite     = 1'b0;
        Branch       = 1'b0;
        Uncondbranch = 1'b0;
        ALUOp        = 4'b0000;
        SignOp       = 2'b00;

        casez (opcode)

            //-------------------------------------------------
            // R-type Instructions: AND, ORR, ADD, SUB
            //-------------------------------------------------
            localparam Itype  = 2'b00;
            localparam Dtype  = 2'b01;
            localparam CBtype = 2'b10;

            localparam Btype  = 2'b11;
// R-type
`OPCODE_ANDREG: begin
  RegWrite = 1'b1;
  ALUOp    = 4'b0000;  // AND
  SignOp   = Itype;    // unused here; any is fine
end

`OPCODE_ORRREG: begin
  RegWrite = 1'b1;
  ALUOp    = 4'b0001;  // OR
  SignOp   = Itype;
end

`OPCODE_ADDREG: begin
  RegWrite = 1'b1;
  ALUOp    = 4'b0010;  // ADD  <-- was 0000
  SignOp   = Itype;
end

`OPCODE_SUBREG: begin
  RegWrite = 1'b1;
  ALUOp    = 4'b0110;  // SUB
  SignOp   = Itype;
end

// I-type (ADDI/SUBI)
`OPCODE_ADDIMM: begin
  ALUSrc   = 1'b1;
  RegWrite = 1'b1;
  ALUOp    = 4'b0010;  // ADD
  SignOp   = Itype;    // 12-bit zero-extend
end

`OPCODE_SUBIMM: begin
  ALUSrc   = 1'b1;
  RegWrite = 1'b1;
  ALUOp    = 4'b0110;  // SUB
  SignOp   = Itype;
end

// MOVZ (handled specially in SignExtender under CBtype)
`OPCODE_MOVZ: begin
  ALUSrc   = 1'b1;
  RegWrite = 1'b1;
  ALUOp    = 4'b0111;  // PassB
  SignOp   = CBtype;   // lets SExt do MOVZ shift logic
end

// B (unconditional)
`OPCODE_B: begin
  Uncondbranch = 1'b1;
  ALUOp        = 4'b0000; // don't care
  SignOp       = Btype;   // 26-bit << 2   <-- was 2'b01
end

// CBZ
`OPCODE_CBZ: begin
  Reg2Loc = 1'b1;
  Branch  = 1'b1;
  ALUOp   = 4'b0111;  // PassB (zero test via ALU Zero)
  SignOp  = CBtype;   // 19-bit << 2      <-- was 2'b01
end

// D-type
`OPCODE_LDUR: begin
  ALUSrc   = 1'b1;
  MemtoReg = 1'b1;
  RegWrite = 1'b1;
  MemRead  = 1'b1;
  ALUOp    = 4'b0010; // ADD (base + offset)
  SignOp   = Dtype;   // 9-bit
end

`OPCODE_STUR: begin
  Reg2Loc  = 1'b1;
  ALUSrc   = 1'b1;
  MemWrite = 1'b1;
  ALUOp    = 4'b0010; // ADD (base + offset)
  SignOp   = Dtype;
end

            //-------------------------------------------------
            // Default: Do nothing (NOP)
            //-------------------------------------------------
            default: begin
                // All signals remain at default 0
            end

        endcase
    end

endmodule

`default_nettype wire




