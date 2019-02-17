module id_stage (
    input  wire        clk,
    input  wire        rst,

    // From IF/ID pipeline
    input  wire [31:0] id_pc,
    input  wire [31:0] id_instruction,

    // Writeback inputs (from WB stage)
    input  wire        wb_int_we,
    input  wire        wb_fp_we,
    input  wire [4:0]  wb_int_rd,
    input  wire [4:0]  wb_fp_rd,
    input  wire [31:0] wb_int_wdata,
    input  wire [31:0] wb_fp_wdata,

    // Outputs to ID/EX pipeline
    output wire [31:0] id_ex_pc,
    output wire [31:0] id_ex_rs1_data,
    output wire [31:0] id_ex_rs2_data,
    output wire [31:0] id_ex_frs1_data,
    output wire [31:0] id_ex_frs2_data,

    output wire [4:0]  id_ex_rs1,
    output wire [4:0]  id_ex_rs2,
    output wire [4:0]  id_ex_rd,

    output wire [4:0]  id_ex_falu_opcode,
    output wire [31:0] id_ex_load_imm,
    output wire [31:0] id_ex_store_imm,
    output wire [2:0]  id_ex_rm,
    output wire [1:0]  id_ex_fmt,

    // Control signals
    output wire [1:0]  id_ex_ir_mux,
    output wire        id_ex_mwr,
    output wire        id_ex_b_mux,
    output wire        id_ex_werf,
    output wire        id_ex_move_en,
    output wire        id_ex_move_dir,
    output wire        id_ex_cvt_en,
    output wire        id_ex_is_unsigned,
    output wire        id_ex_wb_sel,
    output wire        id_ex_wb_fp_en,
    output wire        id_ex_wb_int_en
);

    // =========================
    // Decoder
    // =========================
    wire [4:0] rs1, rs2, rd, func5, falu_opcode;
    wire [6:0] opcode;
    wire [31:0] load_imm, store_imm;
    wire [2:0] load_width, store_width, rm;
    wire [1:0] fmt;

    decoder u_decoder (
        .instruction  (id_instruction),
        .rs1_addr     (rs1),
        .rs2_addr     (rs2),
        .rd_addr      (rd),
        .falu_opcode  (falu_opcode),
        .func5        (func5),
        .opcode       (opcode),
        .load_imm     (load_imm),
        .load_width   (load_width),
        .store_width  (store_width),
        .store_imm    (store_imm),
        .rm           (rm),
        .fmt          (fmt)
    );

    // =========================
    // Control Unit
    // =========================
    control_unit u_ctrl (
        .opcode       (opcode),
        .func5        (func5),
        .ir_mux       (id_ex_ir_mux),
        .mwr          (id_ex_mwr),
        .b_mux        (id_ex_b_mux),
        .werf         (id_ex_werf),
        .move_en      (id_ex_move_en),
        .move_dir     (id_ex_move_dir),
        .cvt_en       (id_ex_cvt_en),
        .is_unsigned  (id_ex_is_unsigned),
        .wb_sel       (id_ex_wb_sel),
        .wb_fp_en     (id_ex_wb_fp_en),
        .wb_int_en    (id_ex_wb_int_en)
    );

    // =========================
    // Integer Register File
    // =========================
    int_regfile u_int_rf (
        .clk           (clk),
        .we            (wb_int_we),
        .rs1           (rs1),
        .rs2           (rs2),
        .write_address (wb_int_rd),
        .data_in       (wb_int_wdata),
        .rdata1        (id_ex_rs1_data),
        .rdata2        (id_ex_rs2_data)
    );

    // =========================
    // Floating Register File
    // =========================
    fp_regfile u_fp_rf (
        .clk            (clk),
        .we             (wb_fp_we),
        .rs1f           (rs1),
        .rs2f           (rs2),
        .write_addressf (wb_fp_rd),
        .data_inf       (wb_fp_wdata),
        .rdata1f        (id_ex_frs1_data),
        .rdata2f        (id_ex_frs2_data)
    );

    // =========================
    // Pass-through signals to ID/EX
    // =========================
    assign id_ex_pc          = id_pc;
    assign id_ex_rs1         = rs1;
    assign id_ex_rs2         = rs2;
    assign id_ex_rd          = rd;
    assign id_ex_falu_opcode = falu_opcode;
    assign id_ex_load_imm    = load_imm;
    assign id_ex_store_imm   = store_imm;
    assign id_ex_rm          = rm;
    assign id_ex_fmt         = fmt;

endmodule

