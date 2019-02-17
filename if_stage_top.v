module if_stage (
    input  wire        clk,
    input  wire        rst,

    output wire [31:0] if_pc,
    output wire [31:0] if_instruction
);

    // PC register
    pc_block pc_u (
        .clk (clk),
        .rst (rst),
        .pc  (if_pc)
    );

    // Instruction memory
    instruction_memory imem_u (
        .pc          (if_pc),
        .instruction (if_instruction)
    );

endmodule

