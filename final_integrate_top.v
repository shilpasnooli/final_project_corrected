module fp_pipeline_top (
    input wire clk,
    input wire rst
);

    // =====================================================
    // IF stage
    // =====================================================
    wire [31:0] if_pc, if_instruction;

    if_stage IF (
        .clk(clk),
        .rst(rst),
        .if_pc(if_pc),
        .if_instruction(if_instruction)
    );

    // =====================================================
    // IF / ID
    // =====================================================
    wire [31:0] id_pc, id_instruction;

    if_id_pipeline IF_ID (
        .clk(clk),
        .rst(rst),
        .if_pc(if_pc),
        .if_instruction(if_instruction),
        .id_pc(id_pc),
        .id_instruction(id_instruction)
    );

    // =====================================================
    // ID stage
    // =====================================================
    wire [31:0] id_ex_pc;
    wire [31:0] id_rs1_data, id_rs2_data;
    wire [31:0] id_frs1_data, id_frs2_data;
    wire [4:0]  id_rs1, id_rs2, id_rd;
    wire [4:0]  id_falu_opcode;
    wire [31:0] id_load_imm, id_store_imm;
    wire [2:0]  id_rm;
    wire [1:0]  id_fmt;

    wire [1:0]  id_ir_mux;
    wire        id_mwr, id_b_mux, id_werf;
    wire        id_move_en, id_move_dir;
    wire        id_cvt_en, id_is_unsigned;
    wire        id_wb_sel, id_wb_fp_en, id_wb_int_en;

    // Writeback feedback
    wire [31:0] wb_fp_wdata, wb_int_wdata;
    wire        wb_fp_we, wb_int_we;
    wire [4:0]  wb_rd;

    id_stage ID (
        .clk(clk),
        .rst(rst),
        .id_pc(id_pc),
        .id_instruction(id_instruction),

        .wb_int_we(wb_int_we),
        .wb_fp_we(wb_fp_we),
        .wb_int_rd(wb_rd),
        .wb_fp_rd(wb_rd),
        .wb_int_wdata(wb_int_wdata),
        .wb_fp_wdata(wb_fp_wdata),

        .id_ex_pc(id_ex_pc),
        .id_ex_rs1_data(id_rs1_data),
        .id_ex_rs2_data(id_rs2_data),
        .id_ex_frs1_data(id_frs1_data),
        .id_ex_frs2_data(id_frs2_data),

        .id_ex_rs1(id_rs1),
        .id_ex_rs2(id_rs2),
        .id_ex_rd(id_rd),

        .id_ex_falu_opcode(id_falu_opcode),
        .id_ex_load_imm(id_load_imm),
        .id_ex_store_imm(id_store_imm),
        .id_ex_rm(id_rm),
        .id_ex_fmt(id_fmt),

        .id_ex_ir_mux(id_ir_mux),
        .id_ex_mwr(id_mwr),
        .id_ex_b_mux(id_b_mux),
        .id_ex_werf(id_werf),
        .id_ex_move_en(id_move_en),
        .id_ex_move_dir(id_move_dir),
        .id_ex_cvt_en(id_cvt_en),
        .id_ex_is_unsigned(id_is_unsigned),
        .id_ex_wb_sel(id_wb_sel),
        .id_ex_wb_fp_en(id_wb_fp_en),
        .id_ex_wb_int_en(id_wb_int_en)
    );

    // =====================================================
    // ID / EX
    // =====================================================
    wire [31:0] ex_pc;
    wire [31:0] ex_rs1_data, ex_rs2_data;
    wire [31:0] ex_frs1_data, ex_frs2_data;
    wire [4:0]  ex_rs1, ex_rs2, ex_rd;
    wire [4:0]  ex_falu_opcode;
    wire [31:0] ex_load_imm, ex_store_imm;
    wire [2:0]  ex_rm;
    wire [1:0]  ex_fmt;

    wire [1:0]  ex_ir_mux;
    wire        ex_mwr, ex_b_mux, ex_werf;
    wire        ex_move_en, ex_move_dir;
    wire        ex_cvt_en, ex_is_unsigned;
    wire        ex_wb_sel, ex_wb_fp_en, ex_wb_int_en;

    id_ex_pipeline ID_EX (
        .clk(clk),
        .rst(rst),

        .id_pc(id_ex_pc),
        .rs1_data(id_rs1_data),
        .rs2_data(id_rs2_data),
        .frs1_data(id_frs1_data),
        .frs2_data(id_frs2_data),

        .rs1(id_rs1),
        .rs2(id_rs2),
        .rd(id_rd),

        .falu_opcode(id_falu_opcode),
        .load_imm(id_load_imm),
        .store_imm(id_store_imm),
        .rm(id_rm),
        .fmt(id_fmt),

        .ir_mux(id_ir_mux),
        .mwr(id_mwr),
        .b_mux(id_b_mux),
        .werf(id_werf),
        .move_en(id_move_en),
        .move_dir(id_move_dir),
        .cvt_en(id_cvt_en),
        .is_unsigned(id_is_unsigned),
        .wb_sel(id_wb_sel),
        .wb_fp_en(id_wb_fp_en),
        .wb_int_en(id_wb_int_en),

        .ex_pc(ex_pc),
        .ex_rs1_data(ex_rs1_data),
        .ex_rs2_data(ex_rs2_data),
        .ex_frs1_data(ex_frs1_data),
        .ex_frs2_data(ex_frs2_data),

        .ex_rs1(ex_rs1),
        .ex_rs2(ex_rs2),
        .ex_rd(ex_rd),
        .ex_falu_opcode(ex_falu_opcode),
        .ex_load_imm(ex_load_imm),
        .ex_store_imm(ex_store_imm),
        .ex_rm(ex_rm),
        .ex_fmt(ex_fmt),

        .ex_ir_mux(ex_ir_mux),
        .ex_mwr(ex_mwr),
        .ex_b_mux(ex_b_mux),
        .ex_werf(ex_werf),
        .ex_move_en(ex_move_en),
        .ex_move_dir(ex_move_dir),
        .ex_cvt_en(ex_cvt_en),
        .ex_is_unsigned(ex_is_unsigned),
        .ex_wb_sel(ex_wb_sel),
        .ex_wb_fp_en(ex_wb_fp_en),
        .ex_wb_int_en(ex_wb_int_en)
    );

    // =====================================================
    // FORWARDING UNIT
    // =====================================================
    wire [1:0] forwardA, forwardB;
    wire [4:0]  mem_rd;
    wire        mem_werf;

    forwarding_unit FU (
        .ID_EX_rs1(ex_rs1),
        .ID_EX_rs2(ex_rs2),
        .EX_MEM_rd(mem_rd),
        .EX_MEM_regwrite(mem_werf),
        .MEM_WB_rd(wb_rd),
        .MEM_WB_regwrite(wb_fp_we | wb_int_we),
        .forwardA(forwardA),
        .forwardB(forwardB)
    );

    // =====================================================
    // Forwarding MUXes
    // =====================================================
    wire [31:0] fwd_rs1_data, fwd_rs2_data;
    wire [31:0] mem_alu_int;

    forwarding_mux FWD_A (
        .rs_data(ex_rs1_data),
        .ex_data(mem_alu_int),
        .wb_data(wb_int_wdata),
        .sel(forwardA),
        .forw_out(fwd_rs1_data)
    );

    forwarding_mux FWD_B (
        .rs_data(ex_rs2_data),
        .ex_data(mem_alu_int),
        .wb_data(wb_int_wdata),
        .sel(forwardB),
        .forw_out(fwd_rs2_data)
    );

    // =====================================================
    // EX stage
    // =====================================================
    wire [31:0] alu_int_ex, alu_fp_ex;
    wire [31:0] move_fp_ex, move_int_ex, cvt_ex;

    ex_stage EX (
        .id_pc(ex_pc),
        .int_rs1_data(fwd_rs1_data),
        .fp_rs1_data(ex_frs1_data),
        .fp_rs2_data(ex_frs2_data),
        .imm(ex_load_imm),

        .b_mux(ex_b_mux),
        .fp_op(ex_falu_opcode),
        .rm(ex_rm),

        .fmove_en(ex_move_en),
        .move_dir(ex_move_dir),
        .cvt_en(ex_cvt_en),
        .wb_fp_en(ex_wb_fp_en),
        .wb_int_en(ex_wb_int_en),
        .is_unsigned(ex_is_unsigned),

        .ex_pc(),
        .alu_int_out(alu_int_ex),
        .alu_fp_out(alu_fp_ex),
        .move_fp_out(move_fp_ex),
        .move_int_out(move_int_ex),
        .cvt_out(cvt_ex)
    );

    // =====================================================
    // EX / MEM pipeline
    // =====================================================
   // wire [31:0] mem_alu_int;
    wire [31:0]mem_alu_fp;
    wire [31:0] mem_move_fp, mem_move_int, mem_cvt;
   // wire [4:0]  mem_rd;
    //wire        mem_werf;
    wire  mem_mwr, mem_wb_sel;

    ex_mem_pipeline EX_MEM (
        .clk(clk),
        .rst(rst),

        .pc_in(ex_pc),
        .alu_int_in(alu_int_ex),
        .alu_fp_in(alu_fp_ex),
        .move_fp_in(move_fp_ex),
        .move_int_in(move_int_ex),
        .cvt_in(cvt_ex),

        .rd_in(ex_rd),
        .werf_in(ex_werf),
        .mwr_in(ex_mwr),
        .wb_sel_in(ex_wb_sel),

        .pc_out(),
        .alu_int_out(mem_alu_int),
        .alu_fp_out(mem_alu_fp),
        .move_fp_out(mem_move_fp),
        .move_int_out(mem_move_int),
        .cvt_out(mem_cvt),

        .rd_out(mem_rd),
        .werf_out(mem_werf),
        .mwr_out(mem_mwr),
        .wb_sel_out(mem_wb_sel)
    );

    // =====================================================
    // MEM stage
    // =====================================================
    wire [31:0] mem_data;

    mem_stage MEM (
        .clk(clk),

        .pc_in(),
        .alu_int_in(mem_alu_int),
        .alu_fp_in(mem_alu_fp),
        .move_fp_in(mem_move_fp),
        .move_int_in(mem_move_int),
        .cvt_in(mem_cvt),

        .rd_in(mem_rd),
        .werf_in(mem_werf),
        .mwr_in(mem_mwr),
        .wb_sel_in(mem_wb_sel),

        .pc_out(),
        .mem_data_out(mem_data),
        .alu_int_out(),
        .alu_fp_out(),
        .move_fp_out(),
        .move_int_out(),
        .cvt_out(),

        .rd_out(),
        .werf_out(),
        .wb_sel_out()
    );

    // =====================================================
    // MEM / WB pipeline
    // =====================================================
    mem_wb_pipeline MEM_WB (
        .clk(clk),
        .rst(rst),

        .pc_in(),
        .mem_data_in(mem_data),
        .alu_int_in(mem_alu_int),
        .alu_fp_in(mem_alu_fp),
        .move_fp_in(mem_move_fp),
        .move_int_in(mem_move_int),
        .cvt_in(mem_cvt),

        .rd_in(mem_rd),
        .werf_in(mem_werf),
        .wb_sel_in(mem_wb_sel),

        .pc_out(),
        .mem_data_out(),
        .alu_int_out(),
        .alu_fp_out(),
        .move_fp_out(),
        .move_int_out(),
        .cvt_out(),

        .rd_out(wb_rd),
        .werf_out(wb_fp_we),
        .wb_sel_out()
    );

    // =====================================================
    // WRITEBACK stage
    // =====================================================
    assign wb_int_we = ex_wb_int_en;

    writeback_stage WB (
        .alu_int_data(mem_alu_int),
        .alu_fp_data(mem_alu_fp),
        .move_fp_data(mem_move_fp),
        .move_int_data(mem_move_int),
        .cvt_data(mem_cvt),
        .mem_data(mem_data),

        .wb_sel(mem_wb_sel),
        .werf(wb_fp_we),
        .weint(wb_int_we),

        .fp_wdata(wb_fp_wdata),
        .int_wdata(wb_int_wdata)
    );

endmodule

