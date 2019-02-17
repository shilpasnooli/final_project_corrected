module id_ex_pipeline (
    input  wire        clk,
    input  wire        rst,

    input  wire [31:0] id_pc,
    input  wire [31:0] rs1_data,
    input  wire [31:0] rs2_data,
    input  wire [31:0] frs1_data,
    input  wire [31:0] frs2_data,

    input  wire [4:0]  rs1,
    input  wire [4:0]  rs2,
    input  wire [4:0]  rd,

    input  wire [4:0]  falu_opcode,
    input  wire [31:0] load_imm,
    input  wire [31:0] store_imm,
    input  wire [2:0]  rm,
    input  wire [1:0]  fmt,

    input  wire [1:0]  ir_mux,
    input  wire        mwr,
    input  wire        b_mux,
    input  wire        werf,
    input  wire        move_en,
    input  wire        move_dir,
    input  wire        cvt_en,
    input  wire        is_unsigned,
    input  wire        wb_sel,
    input  wire        wb_fp_en,
    input  wire        wb_int_en,

    output reg  [31:0] ex_pc,
    output reg  [31:0] ex_rs1_data,
    output reg  [31:0] ex_rs2_data,
    output reg  [31:0] ex_frs1_data,
    output reg  [31:0] ex_frs2_data,

    output reg  [4:0]  ex_rs1,
    output reg  [4:0]  ex_rs2,
    output reg  [4:0]  ex_rd,

    output reg  [4:0]  ex_falu_opcode,
    output reg  [31:0] ex_load_imm,
    output reg  [31:0] ex_store_imm,
    output reg  [2:0]  ex_rm,
    output reg  [1:0]  ex_fmt,

    output reg  [1:0]  ex_ir_mux,
    output reg         ex_mwr,
    output reg         ex_b_mux,
    output reg         ex_werf,
    output reg         ex_move_en,
    output reg         ex_move_dir,
    output reg         ex_cvt_en,
    output reg         ex_is_unsigned,
    output reg         ex_wb_sel,
    output reg         ex_wb_fp_en,
    output reg         ex_wb_int_en
);

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            ex_pc <= 32'd0;
            ex_rs1_data <= 32'd0;
            ex_rs2_data <= 32'd0;
            ex_frs1_data <= 32'd0;
            ex_frs2_data <= 32'd0;
            ex_rs1 <= 5'd0;
            ex_rs2 <= 5'd0;
            ex_rd  <= 5'd0;
            ex_falu_opcode <= 5'd0;
            ex_load_imm <= 32'd0;
            ex_store_imm <= 32'd0;
            ex_rm <= 3'd0;
            ex_fmt <= 2'd0;
            ex_ir_mux <= 2'd0;
            ex_mwr <= 1'b0;
            ex_b_mux <= 1'b0;
            ex_werf <= 1'b0;
            ex_move_en <= 1'b0;
            ex_move_dir <= 1'b0;
            ex_cvt_en <= 1'b0;
            ex_is_unsigned <= 1'b0;
            ex_wb_sel <= 1'b0;
            ex_wb_fp_en <= 1'b0;
            ex_wb_int_en <= 1'b0;
        end else begin
            ex_pc <= id_pc;
            ex_rs1_data <= rs1_data;
            ex_rs2_data <= rs2_data;
            ex_frs1_data <= frs1_data;
            ex_frs2_data <= frs2_data;
            ex_rs1 <= rs1;
            ex_rs2 <= rs2;
            ex_rd  <= rd;
            ex_falu_opcode <= falu_opcode;
            ex_load_imm <= load_imm;
            ex_store_imm <= store_imm;
            ex_rm <= rm;
            ex_fmt <= fmt;
            ex_ir_mux <= ir_mux;
            ex_mwr <= mwr;
            ex_b_mux <= b_mux;
            ex_werf <= werf;
            ex_move_en <= move_en;
            ex_move_dir <= move_dir;
            ex_cvt_en <= cvt_en;
            ex_is_unsigned <= is_unsigned;
            ex_wb_sel <= wb_sel;
            ex_wb_fp_en <= wb_fp_en;
            ex_wb_int_en <= wb_int_en;
        end
    end

endmodule

