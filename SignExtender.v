`timescale 1ns / 1ps

`define Itype  2'b00
`define Dtype  2'b01
`define CBtype 2'b10
`define Btype  2'b11

module SignExtender(
    output reg [63:0] SignExOut,
    input      [25:0] Instruction,
    input      [1:0]  SignOp
);

always @(*) begin
    case (SignOp)
        `Itype: begin
            // I-Type: 12-bit immediate [21:10], zero-extended
            SignExOut = {52'b0, Instruction[21:10]};
        end

        `Dtype: begin
            // D-Type: 9-bit immediate [20:12], sign-extended
            SignExOut = {{55{Instruction[20]}}, Instruction[20:12]};
        end

        `CBtype: begin
            // This SignOp is used for BOTH CBZ and MOVZ!
            // Need to differentiate between them
            
            // MOVZ pattern: bits [25:23] should be 101
            // (from full instruction bits [31:29] = 110, [28:23] = 100101)
            if (Instruction[25:23] == 3'b101) begin  
                // MOVZ: 16-bit immediate [20:5], shifted left by (hw * 16)
                // hw field is in bits [22:21]
                case (Instruction[22:21])  // hw field
                    2'b00: SignExOut = {48'b0, Instruction[20:5]};         // LSL #0
                    2'b01: SignExOut = {32'b0, Instruction[20:5], 16'b0};  // LSL #16
                    2'b10: SignExOut = {16'b0, Instruction[20:5], 32'b0};  // LSL #32
                    2'b11: SignExOut = {Instruction[20:5], 48'b0};         // LSL #48
                    default: SignExOut = 64'b0;
                endcase
            end
            else begin
                // CBZ: 19-bit immediate [23:5], sign-extended, shifted left by 2
                SignExOut = {{43{Instruction[23]}}, Instruction[23:5], 2'b00};
            end
        end

        `Btype: begin
            // B-Type: 26-bit immediate [25:0], sign-extended, shifted left by 2
            SignExOut = {{36{Instruction[25]}}, Instruction[25:0], 2'b00};
        end

        default: begin
            SignExOut = 64'b0;
        end
    endcase
end

endmodule


