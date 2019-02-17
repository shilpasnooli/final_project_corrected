module ex_mem_pipeline (
    input  wire        clk,
    input  wire        rst,

    // =============================
    // Inputs from EX stage
    // =============================
    input  wire [31:0] alu_int_in,
    input  wire [31:0] alu_fp_in,
    input  wire [31:0] move_fp_in,
    input  wire [31:0] move_int_in,
    input  wire [31:0] cvt_in,
    input  wire [31:0] pc_in,

    input  wire [4:0]  rd_in,

    input  wire        werf_in,
    input  wire        mwr_in,
    input  wire        wb_sel_in,
    

    // =============================
    // Outputs to MEM stage
    // =============================
    output reg  [31:0] alu_int_out,
    output reg  [31:0] alu_fp_out,
    output reg  [31:0] move_fp_out,
    output reg  [31:0] move_int_out,
    output reg  [31:0] cvt_out,
    output reg  [31:0] pc_out,

    output reg  [4:0]  rd_out,

    output reg         werf_out,
    output reg         mwr_out,
    output reg         wb_sel_out
);

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            alu_int_out  <= 32'd0;
            alu_fp_out   <= 32'd0;
            move_fp_out  <= 32'd0;
            move_int_out <= 32'd0;
            cvt_out      <= 32'd0;
            rd_out       <= 5'd0;
            pc_out       <= 32'd0;

            werf_out     <= 1'b0;
            mwr_out      <= 1'b0;
            wb_sel_out   <= 1'b0;
        end
        else begin
            alu_int_out  <= alu_int_in;
            alu_fp_out   <= alu_fp_in;
            move_fp_out  <= move_fp_in;
            move_int_out <= move_int_in;
            cvt_out      <= cvt_in;
            rd_out       <= rd_in;
            pc_out       <= pc_in;

            werf_out     <= werf_in;
            mwr_out      <= mwr_in;
            wb_sel_out   <= wb_sel_in;
        end
    end

endmodule

