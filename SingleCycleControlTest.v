`timescale 1ns / 1ps


module SC_Control_tb;


    // Inputs
    reg [10:0] opcode;
    
    // Outputs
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
    
    // Test tracking
    integer test_count = 0;
    integer pass_count = 0;
    integer fail_count = 0;
    
    // Random seed for invalid opcode generation
    integer seed = 42;
    
    // Instantiate the Unit Under Test (UUT)
    SC_Control uut (
        .opcode(opcode),
        .Reg2Loc(Reg2Loc),
        .ALUSrc(ALUSrc),
        .MemtoReg(MemtoReg),
        .RegWrite(RegWrite),
        .MemRead(MemRead),
        .MemWrite(MemWrite),
        .Branch(Branch),
        .Uncondbranch(Uncondbranch),
        .ALUOp(ALUOp),
        .SignOp(SignOp)
    );
    
    // Task to check expected values
    task check_outputs;
        input [10:0] test_opcode;
        input exp_Reg2Loc;
        input exp_ALUSrc;
        input exp_MemtoReg;
        input exp_RegWrite;
        input exp_MemRead;
        input exp_MemWrite;
        input exp_Branch;
        input exp_Uncondbranch;
        input [3:0] exp_ALUOp;
        input [1:0] exp_SignOp;
        input [255:0] test_name;
        
        begin
            test_count = test_count + 1;
            #10; // Wait for outputs to settle
            
            if (Reg2Loc !== exp_Reg2Loc || 
                ALUSrc !== exp_ALUSrc || 
                MemtoReg !== exp_MemtoReg ||
                RegWrite !== exp_RegWrite || 
                MemRead !== exp_MemRead || 
                MemWrite !== exp_MemWrite ||
                Branch !== exp_Branch ||
                Uncondbranch !== exp_Uncondbranch ||
                ALUOp !== exp_ALUOp ||
                SignOp !== exp_SignOp) begin
                
                $display("ERROR: Test %0d FAILED - %s", test_count, test_name);
                $display("  Opcode: 11'b%b", test_opcode);
                $display("  Expected: Reg2Loc=%b ALUSrc=%b MemtoReg=%b RegWrite=%b MemRead=%b MemWrite=%b Branch=%b Uncondbranch=%b ALUOp=%b SignOp=%b",
                         exp_Reg2Loc, exp_ALUSrc, exp_MemtoReg, exp_RegWrite, exp_MemRead, exp_MemWrite, exp_Branch, exp_Uncondbranch, exp_ALUOp, exp_SignOp);
                $display("  Got:      Reg2Loc=%b ALUSrc=%b MemtoReg=%b RegWrite=%b MemRead=%b MemWrite=%b Branch=%b Uncondbranch=%b ALUOp=%b SignOp=%b",
                         Reg2Loc, ALUSrc, MemtoReg, RegWrite, MemRead, MemWrite, Branch, Uncondbranch, ALUOp, SignOp);
                fail_count = fail_count + 1;
            end else begin
                $display("PASS: Test %0d - %s", test_count, test_name);
                pass_count = pass_count + 1;
            end
        end
    endtask
    
    // Task to test instruction with don't care bits
    task test_with_dont_cares;
        input [10:0] base_opcode;
        input [10:0] dont_care_mask; // 1 = don't care, 0 = fixed
        input exp_Reg2Loc;
        input exp_ALUSrc;
        input exp_MemtoReg;
        input exp_RegWrite;
        input exp_MemRead;
        input exp_MemWrite;
        input exp_Branch;
        input exp_Uncondbranch;
        input [3:0] exp_ALUOp;
        input [1:0] exp_SignOp;
        input [255:0] instr_name;
        
        integer i, num_combinations, dc_count;
        reg [10:0] test_opcode;
        reg [255:0] full_test_name;
        
        begin
            // Count don't care bits
            dc_count = 0;
            for (i = 0; i < 11; i = i + 1) begin
                if (dont_care_mask[i]) dc_count = dc_count + 1;
            end
            
            num_combinations = 1 << dc_count; // 2^dc_count
            
            // Test all combinations
            for (i = 0; i < num_combinations; i = i + 1) begin
                test_opcode = base_opcode;
                
                // Apply don't care bit pattern
                begin : apply_dc_bits
                    integer bit_pos, dc_idx, pattern_bit;
                    dc_idx = 0;
                    for (bit_pos = 0; bit_pos < 11; bit_pos = bit_pos + 1) begin
                        if (dont_care_mask[bit_pos]) begin
                            pattern_bit = (i >> dc_idx) & 1;
                            test_opcode[bit_pos] = pattern_bit;
                            dc_idx = dc_idx + 1;
                        end
                    end
                end
                
                opcode = test_opcode;
                $sformat(full_test_name, "%s (variant %0d/%0d)", instr_name, i+1, num_combinations);
                check_outputs(test_opcode, exp_Reg2Loc, exp_ALUSrc, exp_MemtoReg, exp_RegWrite, 
                            exp_MemRead, exp_MemWrite, exp_Branch, exp_Uncondbranch, exp_ALUOp, exp_SignOp, full_test_name);
            end
        end
    endtask
    
    // Task to check if opcode matches any valid instruction
    function is_valid_opcode;
        input [10:0] op;
        begin
            is_valid_opcode = 0;
            casez (op)
                11'b10001011000: is_valid_opcode = 1; // AND/ADD
                11'b10101010000: is_valid_opcode = 1; // ORR
                11'b11001011000: is_valid_opcode = 1; // SUB
                11'b1001000100?: is_valid_opcode = 1; // ADDI
                11'b1101000100?: is_valid_opcode = 1; // SUBI
                11'b110100101??: is_valid_opcode = 1; // MOVZ
                11'b000101?????: is_valid_opcode = 1; // B
                11'b10110100???: is_valid_opcode = 1; // CBZ
                11'b11111000010: is_valid_opcode = 1; // LDUR
                11'b11111000000: is_valid_opcode = 1; // STUR
            endcase
        end
    endfunction
    
    initial begin
        // Initialize VCD dump
        $dumpfile("control_unit_tb.vcd");
        $dumpvars(0, SC_Control_tb);
        
        $display("\n========================================");
        $display("Starting Control Unit Testbench");
        $display("========================================\n");
        
        // Initialize inputs
        opcode = 0;
        #5;
        
        // Test AND/ADD Register (opcode: 10001011000)
        // No don't care bits
        $display("\n--- Testing AND/ADD Register ---");
        test_with_dont_cares(
            11'b10001011000,  // base opcode
            11'b00000000000,  // no don't cares
            1'b0, 1'b0, 1'b0, 1'b1, 1'b0, 1'b0, 1'b0, 1'b0, 4'b0000, 2'b00,
            "AND/ADD Register"
        );
        
        // Test ORR Register (opcode: 10101010000)
        $display("\n--- Testing ORR Register ---");
        test_with_dont_cares(
            11'b10101010000,
            11'b00000000000,
            1'b0, 1'b0, 1'b0, 1'b1, 1'b0, 1'b0, 1'b0, 1'b0, 4'b0001, 2'b00,
            "ORR Register"
        );
        
        // Test SUB Register (opcode: 11001011000)
        $display("\n--- Testing SUB Register ---");
        test_with_dont_cares(
            11'b11001011000,
            11'b00000000000,
            1'b0, 1'b0, 1'b0, 1'b1, 1'b0, 1'b0, 1'b0, 1'b0, 4'b0110, 2'b00,
            "SUB Register"
        );
        
        // Test ADDI (opcode: 1001000100? - 1 don't care bit)
        $display("\n--- Testing ADDI ---");
        test_with_dont_cares(
            11'b10010001000,  // base with bit 0 = 0
            11'b00000000001,  // bit 0 is don't care
            1'b0, 1'b1, 1'b0, 1'b1, 1'b0, 1'b0, 1'b0, 1'b0, 4'b0010, 2'b00,
            "ADDI"
        );
        
        // Test SUBI (opcode: 1101000100? - 1 don't care bit)
        $display("\n--- Testing SUBI ---");
        test_with_dont_cares(
            11'b11010001000,
            11'b00000000001,
            1'b0, 1'b1, 1'b0, 1'b1, 1'b0, 1'b0, 1'b0, 1'b0, 4'b0110, 2'b00,
            "SUBI"
        );
        
        // Test MOVZ (opcode: 110100101?? - 2 don't care bits)
        $display("\n--- Testing MOVZ ---");
        test_with_dont_cares(
            11'b11010010100,
            11'b00000000011,  // bits 1:0 are don't care
            1'b0, 1'b1, 1'b0, 1'b1, 1'b0, 1'b0, 1'b0, 1'b0, 4'b0111, 2'b10,
            "MOVZ"
        );
        
        // Test B (opcode: 000101????? - 5 don't care bits)
        $display("\n--- Testing B (Unconditional Branch) ---");
        test_with_dont_cares(
            11'b00010100000,
            11'b00000011111,  // bits 4:0 are don't care
            1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b1, 4'b0000, 2'b01,
            "B"
        );
        
        // Test CBZ (opcode: 10110100??? - 3 don't care bits)
        $display("\n--- Testing CBZ ---");
        test_with_dont_cares(
            11'b10110100000,
            11'b00000000111,  // bits 2:0 are don't care
            1'b1, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b1, 1'b0, 4'b0111, 2'b01,
            "CBZ"
        );
        
        // Test LDUR (opcode: 11111000010)
        $display("\n--- Testing LDUR ---");
        test_with_dont_cares(
            11'b11111000010,
            11'b00000000000,
            1'b0, 1'b1, 1'b1, 1'b1, 1'b1, 1'b0, 1'b0, 1'b0, 4'b0010, 2'b01,
            "LDUR"
        );
        
        // Test STUR (opcode: 11111000000)
        $display("\n--- Testing STUR ---");
        test_with_dont_cares(
            11'b11111000000,
            11'b00000000000,
            1'b1, 1'b1, 1'b0, 1'b0, 1'b0, 1'b1, 1'b0, 1'b0, 4'b0010, 2'b01,
            "STUR"
        );
        
        // Test 10 random invalid opcodes (default behavior)
        $display("\n--- Testing Invalid Opcodes (Default Behavior) ---");
        begin : test_invalid_opcodes
            integer j;
            reg [10:0] random_opcode;
            reg found_invalid;
            integer attempts;
            
            for (j = 0; j < 10; j = j + 1) begin
                found_invalid = 0;
                attempts = 0;
                
                // Generate random invalid opcode (max 100 attempts)
                while (!found_invalid && attempts < 100) begin
                    random_opcode = $random(seed) & 11'h7FF; // 11-bit random value
                    if (!is_valid_opcode(random_opcode)) begin
                        found_invalid = 1;
                    end
                    attempts = attempts + 1;
                end
                
                if (found_invalid) begin
                    opcode = random_opcode;
                    check_outputs(random_opcode, 
                                1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 4'b0000, 2'b00,
                                "Invalid Opcode (Default)");
                end else begin
                    $display("Warning: Could not generate unique invalid opcode after 100 attempts");
                end
            end
        end
        
        // Final summary
        #10;
        $display("\n========================================");
        $display("Test Summary");
        $display("========================================");
        $display("Total Tests: %0d", test_count);
        $display("Passed:      %0d", pass_count);
        $display("Failed:      %0d", fail_count);
        
        if (fail_count == 0) begin
            $display("\n*** ALL TESTS PASSED ***\n");
        end else begin
            $display("\n*** SOME TESTS FAILED ***\n");
        end
        
        $display("VCD file generated: control_unit_tb.vcd\n");
        $finish;
    end


endmodule


