module mem_stage (
    input  wire        clk,

    // =============================
    // Inputs from EX/MEM pipeline
    // =============================
    input  wire [31:0] alu_int_in,     // address
    input  wire [31:0] alu_fp_in,
    input  wire [31:0] move_fp_in,
    input  wire [31:0] move_int_in,
    input  wire [31:0] cvt_in,
    input  wire [31:0] pc_in,

    input  wire [4:0]  rd_in,
    input  wire        werf_in,
    input  wire        mwr_in,
    input  wire        wb_sel_in,       // 1 = load

    // =============================
    // Outputs to MEM/WB pipeline
    // =============================
    output wire [31:0] mem_data_out,
    output wire [31:0] alu_int_out,
    output wire [31:0] alu_fp_out,
    output wire [31:0] move_fp_out,
    output wire [31:0] move_int_out,
    output wire [31:0] cvt_out,
    output reg  [31:0] pc_out,

    output wire [4:0]  rd_out,
    output wire        werf_out,
    output wire        wb_sel_out
);

    // -----------------------------
    // Data memory
    // -----------------------------
    data_memory dmem (
        .clk        (clk),
        .mem_read   (wb_sel_in),     // load
        .mem_write  (mwr_in),        // store
        .addr       (alu_int_in),
        .write_data (move_int_in),   // store data (INT)
        .read_data  (mem_data_out)
    );

    // -----------------------------
    // Pass-through signals
    // -----------------------------
    assign alu_int_out  = alu_int_in;
    assign alu_fp_out   = alu_fp_in;
    assign move_fp_out  = move_fp_in;
    assign move_int_out = move_int_in;
    assign cvt_out      = cvt_in;

    assign rd_out       = rd_in;
    assign werf_out     = werf_in;
    assign wb_sel_out   = wb_sel_in;

endmodule

