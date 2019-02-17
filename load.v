module data_memory (
    input  wire        clk,
    input  wire        mem_read,
    input  wire        mem_write,
    input  wire [31:0] addr,
    input  wire [31:0] write_data,
    output reg  [31:0] read_data
);

    reg [31:0] mem [0:255];   // 256 words

    initial begin
        $readmemh("memory.hex", mem);
    end

    wire [31:0] word_addr = addr[9:2]; // word aligned

    always @(*) begin
        if (mem_read)
            read_data = mem[word_addr];
        else
            read_data = 32'b0;
    end

    always @(posedge clk) begin
        if (mem_write)
            mem[word_addr] <= write_data;
    end

endmodule


////////////////////////////////////////////////////////////////////////

/*module flw_fsw_top (
    input  wire        clk,

    input  wire [31:0] int_rs1,   // base register
    input  wire [31:0] imm,        // offset

    input  wire [4:0]  fp_rs2,     // FSW source
    input  wire [4:0]  fp_rd,      // FLW destination

    input  wire        mem_read,
    input  wire        mem_write,
    input  wire        fp_reg_write
);

    wire [31:0] addr;
    wire [31:0] mem_data;
    wire [31:0] fp_rs2_data;

    // ---------------------------------
    // Address calculation: base + offset
    // ---------------------------------
    ripplecarryadder_32bit ADDR_ADD (
        .a(int_rs1),
        .b(imm),
        .cin(1'b0),
        .sum(addr)
    );

    // ---------------------------------
    // FP Register File (YOUR VERSION)
    // ---------------------------------
    fp_regfile FP_RF (
        .clk(clk),
        .we(fp_reg_write),
        .rs1f(5'd0),              // not used for FLW/FSW
        .rs2f(fp_rs2),             // used in FSW
        .write_addressf(fp_rd),    // used in FLW
        .data_inf(mem_data),       // memory--> FP reg
        .rdata1f(),                // unused
        .rdata2f(fp_rs2_data)      // FP reg--> memory
    );

    // ---------------------------------
    // Data Memory
    // ---------------------------------
    data_memory DM (
        .clk(clk),
        .mem_read(mem_read),
        .mem_write(mem_write),
        .addr(addr),
        .write_data(fp_rs2_data),
        .read_data(mem_data)
    );

endmodule*/

