/*module writeback_stage (
    // =============================
    // Inputs from MEM/WB pipeline
    // =============================
    input  wire [31:0] mem_data,
    input  wire [31:0] alu_int,
    input  wire [31:0] alu_fp,
    input  wire [31:0] move_fp,
    input  wire [31:0] move_int,
    input  wire [31:0] cvt_data,

    input  wire [4:0]  rd,
    input  wire        werf,        // global write enable
    input  wire [2:0]  wb_sel,      // writeback select
    input  wire        wb_fp,       // 1 = FP regfile, 0 = INT regfile

    // =============================
    // Outputs to regfiles
    // =============================
    output reg  [31:0] int_wdata,
    output reg  [31:0] fp_wdata,
    output reg  [4:0]  waddr,

    output reg         we_int,
    output reg         we_fp
);

    // wb_sel encoding
    localparam WB_ALU_INT = 3'b000;
    localparam WB_ALU_FP  = 3'b001;
    localparam WB_MEM     = 3'b010;
    localparam WB_MOVE    = 3'b011;
    localparam WB_CVT     = 3'b100;

    always @(*) begin
        // ---------------- default ----------------
        int_wdata = 32'd0;
        fp_wdata  = 32'd0;
        waddr     = rd;

        we_int = 1'b0;
        we_fp  = 1'b0;

        if (werf) begin
            case (wb_sel)

                WB_ALU_INT: begin
                    int_wdata = alu_int;
                    we_int    = 1'b1;
                end

                WB_ALU_FP: begin
                    fp_wdata = alu_fp;
                    we_fp    = 1'b1;
                end

                WB_MEM: begin
                    if (wb_fp) begin
                        fp_wdata = mem_data;
                        we_fp    = 1'b1;
                    end else begin
                        int_wdata = mem_data;
                        we_int    = 1'b1;
                    end
                end

                WB_MOVE: begin
                    if (wb_fp) begin
                        fp_wdata = move_fp;
                        we_fp    = 1'b1;
                    end else begin
                        int_wdata = move_int;
                        we_int    = 1'b1;
                    end
                end

                WB_CVT: begin
                    if (wb_fp) begin
                        fp_wdata = cvt_data;
                        we_fp    = 1'b1;
                    end else begin
                        int_wdata = cvt_data;
                        we_int    = 1'b1;
                    end
                end

                default: begin
                    we_int = 1'b0;
                    we_fp  = 1'b0;
                end
            endcase
        end
    end

endmodule*/


module writeback_stage (
    input  wire [31:0] alu_int_data,
    input  wire [31:0] alu_fp_data,
    input  wire [31:0] move_fp_data,
    input  wire [31:0] move_int_data,
    input  wire [31:0] cvt_data,
    input  wire [31:0] mem_data,

    input  wire        wb_sel,
    input  wire        werf,
    input  wire        weint,

    output reg  [31:0] fp_wdata,
    output reg  [31:0] int_wdata
);

    always @(*) begin
        fp_wdata  = 32'd0;
        int_wdata = 32'd0;

        // FP register writeback
        if (werf) begin
            if (wb_sel)
                fp_wdata = mem_data;
            else if (move_fp_data != 32'd0)
                fp_wdata = move_fp_data;
            else if (cvt_data != 32'd0)
                fp_wdata = cvt_data;
            else
                fp_wdata = alu_fp_data;
        end

        // INT register writeback
        if (weint) begin
            if (wb_sel)
                int_wdata = mem_data;
            else if (move_int_data != 32'd0)
                int_wdata = move_int_data;
            else
                int_wdata = alu_int_data;
        end
    end

endmodule


