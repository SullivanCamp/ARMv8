`timescale 1ns / 1ps
module InstructionMemory(Data, Address);
   parameter T_rd = 20;
   parameter MemSize = 40;
   
   output [31:0] Data;
   input [63:0]  Address;
   reg [31:0] 	 Data;
   
   always @ (Address) begin
      case(Address)
	// Test Program 1 (unchanged)
	63'h000: Data = 32'hF84003E9;
	63'h004: Data = 32'hF84083EA;
	63'h008: Data = 32'hF84103EB;
	63'h00c: Data = 32'hF84183EC;
	63'h010: Data = 32'hF84203ED;
	63'h014: Data = 32'hAA0B014A;
	63'h018: Data = 32'h8A0A018C;
	63'h01c: Data = 32'hB400008C;
	63'h020: Data = 32'h8B0901AD;
	63'h024: Data = 32'hCB09018C;
	63'h028: Data = 32'h17FFFFFD;
	63'h02c: Data = 32'hF80203ED;
	63'h030: Data = 32'hF84203ED;

	/* Test Program 2: MOVZ Test
	 * Assembly (verified with GNU as):
	 * movz x9, #0x5678
	 * movz x10, #0x1234, lsl #16
	 * orr x9, x9, x10
	 * stur x9, [xzr, #40]
	 * ldur x10, [xzr, #40]
	 */
	63'h048: Data = 32'hD29BDE09;  // MOVZ X9, #0xDEF0
	63'h04C: Data = 32'hF2B35789;  // MOVK X9, #0x9ABC, LSL #16
	63'h050: Data = 32'hF2CACF09;  // MOVK X9, #0x5678, LSL #32
	63'h054: Data = 32'hF2E24689;  // MOVK X9, #0x1234, LSL #48
	63'h058: Data = 32'hF80283E9;  // STUR X9, [XZR, #40]
	63'h05C: Data = 32'hF84283EA;  // LDUR X10, [XZR, #40]


	default: Data = 32'hXXXXXXXX;
      endcase
   end
endmodule
