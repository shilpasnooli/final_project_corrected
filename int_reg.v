/*module int_regfile (
    input  wire        clk,
    input  wire        we,           // write enable
    input  wire [4:0]  rs1,          // source register 1 (used for address in FLW/FSW)
    input  wire [4:0]  rs2,          // optional second read port
    input  wire [4:0]  write_address,           // destination register for writes
    input  wire [31:0] data_in,        // data to write
    output wire [31:0] rdata1,       // read data 1
    output wire [31:0] rdata2        // read data 2
);

    // 32 integer registers
    reg [31:0] mem_reg [0:31];

    initial
    begin 
     $readmemh ("data.hex",mem_reg);
end


    // Reads (combinational)
    assign rdata1 = mem_reg[rs1];
    assign rdata2 = mem_reg[rs2];

    // Writes (synchronous)
    always @(posedge clk) 
    begin
        if (we)
        begin
            mem_reg[write_address] <= data_in;
        end
    end
endmodule*/


module int_regfile (
    input  wire        clk,
    input  wire        we,
    input  wire [4:0]  rs1,
    input  wire [4:0]  rs2,
    input  wire [4:0]  write_address,
    input  wire [31:0] data_in,
    output wire [31:0] rdata1,
    output wire [31:0] rdata2
);

    // 32 integer registers
    reg [31:0] mem_reg [0:31];

    // Optional simulation initialization
    initial begin
        $readmemh("data.hex", mem_reg);
        mem_reg[0] = 32'd0;   // x0 must be zero
    end

    // Combinational reads
    assign rdata1 = (rs1 == 5'd0) ? 32'd0 : mem_reg[rs1];
    assign rdata2 = (rs2 == 5'd0) ? 32'd0 : mem_reg[rs2];

    // Synchronous write (ignore writes to x0)
    always @(posedge clk) begin
        if (we && (write_address != 5'd0))
            mem_reg[write_address] <= data_in;
    end

endmodule

