/*module instruction_memory (
    
    input  wire [31:0] pc,
    output  [31:0] instruction
);

    reg [31:0] imem [0:255];     // 256 words x 32-bit instruction memory

      assign  instruction = imem[pc[31:2]];  //pc[1:0] are dropped --> 4-byte aligned instructions
    
      initial begin
        $readmemh("im_program.hex", imem);
    end

endmodule*/

module instruction_memory (
    input  wire [31:0] pc,
    output wire [31:0] instruction
);

    reg [31:0] imem [0:255];

    assign instruction = imem[pc[9:2]];

    initial begin
        $readmemh("im_program.hex", imem);
    end

endmodule


