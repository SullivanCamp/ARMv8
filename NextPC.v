//==============================================================
// NextPC Logic for ARMv8 Datapath
// Determines the next Program Counter value
//==============================================================


module NextPClogic(
    output reg [63:0] NextPC,
    input      [63:0] CurrentPC,
    input      [63:0] SignExtImm64,
    input             Branch,
    input             ALUZero,
    input             Uncondbranch
);


    //==========================================================
    // Combinational next PC logic
    //==========================================================
    always @(*) begin
        // Default: next sequential instruction (PC + 4)
        NextPC = CurrentPC + 64'd4;


        // Conditional or unconditional branch
        if (Uncondbranch == 1'b1)
            NextPC = CurrentPC + SignExtImm64; // Unconditional branch
        else if (Branch == 1'b1 && ALUZero == 1'b1)
            NextPC = CurrentPC + SignExtImm64; // Conditional branch (taken)
        // Otherwise, keep default (PC + 4)
    end


endmodule