module ex_stage (
    // =============================
    // Inputs from ID/EX pipeline
    // =============================
    input  wire [31:0] id_pc,
    input  wire [31:0] int_rs1_data,
    input  wire [31:0] fp_rs1_data,
    input  wire [31:0] fp_rs2_data,
    input  wire [31:0] imm,

    input  wire        b_mux,        // 0: rs2, 1: imm
    input  wire [4:0]  fp_op,
    input  wire [2:0]  rm,

    input  wire        fmove_en,
    input  wire        move_dir,
    input  wire        cvt_en,
    input  wire        wb_fp_en,
    input  wire        wb_int_en,
    input  wire        is_unsigned,

    // =============================
    // Outputs to EX/MEM pipeline
    // =============================
    output wire [31:0] ex_pc,
    output wire [31:0] alu_int_out,
    output wire [31:0] alu_fp_out,
    output wire [31:0] move_fp_out,
    output wire [31:0] move_int_out,
    output wire [31:0] cvt_out
);

    // =============================
    // Integer ALU (address calc)
    // =============================
    wire [31:0] int_b_sel;

    assign int_b_sel = b_mux ? imm : fp_rs2_data;

    ripplecarryadder_32bit int_alu (
        .a   (int_rs1_data),
        .b   (int_b_sel),
        .cin (1'b0),
        .sum (alu_int_out),
        .cout()
    );

    // =============================
    // FP ALU
    // =============================
    fp_alu_top fp_alu (
        .fp_rs1   (fp_rs1_data),
        .fp_rs2   (fp_rs2_data),
        .fp_op    (fp_op),
        .rm       (rm),
        .fp_result(alu_fp_out)
    );

    // =============================
    // FP MOVE unit
    // =============================
    fp_move_unit fmove_u (
        .fmove_en (fmove_en),
        .move_dir (move_dir),
        .int_rs1  (int_rs1_data),
        .fp_rs1   (fp_rs1_data),
        .fp_rd    (move_fp_out),
        .int_rd   (move_int_out)
    );

    // =============================
    // Convert unit
    // =============================
   conver cvt_u (
    .cvt_en     (cvt_en),
    .wb_fp_en   (wb_fp_en),
    .wb_int_en  (wb_int_en),
    .is_unsigned(is_unsigned),
    .rm         (rm),
    .rs1        (wb_fp_en ? int_rs1_data : fp_rs1_data), 
    .rd         (cvt_out)
); 
endmodule

