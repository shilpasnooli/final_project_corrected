module fp_alu_top (
    input  wire [31:0] fp_rs1,
    input  wire [31:0] fp_rs2,
    input  wire [4:0]  fp_op,     // FP opcode
    input  wire [2:0]  rm,        // rounding mode

    output reg  [31:0] fp_result
);

    // =====================================================
    // FP operation encoding
    // =====================================================
    localparam [4:0]
        FP_ADD  = 5'b00001,
        FP_SUB  = 5'b00010,
        FP_MUL  = 5'b00011,
        FP_DIV  = 5'b00100,
        FP_SQRT = 5'b00101,

        FP_MIN  = 5'b00110,
        FP_MAX  = 5'b00111,
        FP_EQ   = 5'b01000,
        FP_LT   = 5'b01001,
        FP_LE   = 5'b01010;

    // =====================================================
    // Arithmetic CORE outputs
    // =====================================================
    wire        sign_add, sign_sub, sign_mul, sign_div, sign_sqrt;
    wire [7:0]  exp_add,  exp_sub,  exp_mul,  exp_div,  exp_sqrt;
    wire [24:0] mant_add, mant_sub, mant_mul, mant_div, mant_sqrt;
    wire        nan_add,  nan_sub,  nan_mul,  nan_div,  nan_sqrt;
    wire        inf_add,  inf_sub,  inf_mul,  inf_div,  inf_sqrt;

    // =====================================================
    // Instantiate FP arithmetic cores
    // =====================================================
    fp_add_core add_u (
        .a(fp_rs1), .b(fp_rs2),
        .sign_out(sign_add), .exp_out(exp_add),
        .mant_out(mant_add), .is_nan(nan_add), .is_inf(inf_add)
    );

    fp_sub_core sub_u (
        .a(fp_rs1), .b(fp_rs2),
        .sign_out(sign_sub), .exp_out(exp_sub),
        .mant_out(mant_sub), .is_nan(nan_sub), .is_inf(inf_sub)
    );

    fp_mul_core mul_u (
        .a(fp_rs1), .b(fp_rs2),
        .sign_out(sign_mul), .exp_out(exp_mul),
        .mant_out(mant_mul), .is_nan(nan_mul), .is_inf(inf_mul)
    );

    fp_div_core div_u (
        .a(fp_rs1), .b(fp_rs2),
        .sign_out(sign_div), .exp_out(exp_div),
        .mant_out(mant_div), .is_nan(nan_div), .is_inf(inf_div)
    );

    fp_sqrt_core sqrt_u (
        .a(fp_rs1),
        .sign_out(sign_sqrt), .exp_out(exp_sqrt),
        .mant_out(mant_sqrt), .is_nan(nan_sqrt), .is_inf(inf_sqrt)
    );

    // =====================================================
    // Select arithmetic CORE result
    // =====================================================
    reg        sign_sel;
    reg [7:0]  exp_sel;
    reg [24:0] mant_sel;
    reg        nan_sel;
    reg        inf_sel;

    always @(*) begin
        sign_sel = 1'b0;
        exp_sel  = 8'd0;
        mant_sel = 25'd0;
        nan_sel  = 1'b0;
        inf_sel  = 1'b0;

        case (fp_op)
            FP_ADD:  begin sign_sel=sign_add;  exp_sel=exp_add;  mant_sel=mant_add;  nan_sel=nan_add;  inf_sel=inf_add;  end
            FP_SUB:  begin sign_sel=sign_sub;  exp_sel=exp_sub;  mant_sel=mant_sub;  nan_sel=nan_sub;  inf_sel=inf_sub;  end
            FP_MUL:  begin sign_sel=sign_mul;  exp_sel=exp_mul;  mant_sel=mant_mul;  nan_sel=nan_mul;  inf_sel=inf_mul;  end
            FP_DIV:  begin sign_sel=sign_div;  exp_sel=exp_div;  mant_sel=mant_div;  nan_sel=nan_div;  inf_sel=inf_div;  end
            FP_SQRT: begin sign_sel=sign_sqrt; exp_sel=exp_sqrt; mant_sel=mant_sqrt; nan_sel=nan_sqrt; inf_sel=inf_sqrt; end
            default: begin end
        endcase
    end

    // =====================================================
    // Normalize + Round (ONLY arithmetic ops)
    // =====================================================
    wire [31:0] norm_round_out;

    fp_norm_round norm_round_u (
        .sign_in (sign_sel),
        .exp_in  (exp_sel),
        .mant_in (mant_sel),
        .rm      (rm),
        .is_nan  (nan_sel),
        .is_inf  (inf_sel),
        .fp_out  (norm_round_out)
    );

    // =====================================================
    // Compare operations (NO norm/round)
    // =====================================================
    wire [31:0] fmin_out, fmax_out;
    wire [31:0] flt_out,  feq_out,  fle_out;

    fmin fmin_u (.read_data1(fp_rs1), .read_data2(fp_rs2), .mindata_out(fmin_out));
    fmax fmax_u (.read_data1(fp_rs1), .read_data2(fp_rs2), .maxdata_out(fmax_out));
    flt  flt_u  (.read_data1(fp_rs1), .read_data2(fp_rs2), .ltdata_out (flt_out ));
    feq  feq_u  (.read_data1(fp_rs1), .read_data2(fp_rs2), .eqdata_out (feq_out ));
    fle  fle_u  (.read_data1(fp_rs1), .read_data2(fp_rs2), .leqdata_out(fle_out));

    // =====================================================
    // Final writeback MUX
    // =====================================================
    always @(*) begin
        case (fp_op)
            FP_MIN: fp_result = fmin_out;
            FP_MAX: fp_result = fmax_out;
            FP_EQ : fp_result = feq_out;
            FP_LT : fp_result = flt_out;
            FP_LE : fp_result = fle_out;
            default: fp_result = norm_round_out; // arithmetic ops
        endcase
    end

endmodule
