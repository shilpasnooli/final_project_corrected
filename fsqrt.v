/*module fp_sqrt_core (
    input  wire [31:0] a,

    output reg         sign_out,
    output reg  [7:0]  exp_out,
    output reg  [24:0] mant_out,   // unnormalized mantissa
    output reg         is_nan,
    output reg         is_inf
);

    // -----------------------------
    // Unpack
    // -----------------------------
    wire sign_a      = a[31];
    wire [7:0] exp_a = a[30:23];
    wire [22:0] frac_a = a[22:0];

    reg  [24:0] mant_norm;
    reg  [7:0]  exp_adj;
    reg         exp_odd;

    // NR variables
    reg  [31:0] x0, x1, x2, x3;
    reg  [31:0] a_norm;

    always @(*) begin
        // ---------------- defaults ----------------
        sign_out = 1'b0;
        exp_out  = 8'd0;
        mant_out = 25'd0;
        is_nan   = 1'b0;
        is_inf   = 1'b0;

        x0 = 32'd0;
        x1 = 32'd0;
        x2 = 32'd0;
        x3 = 32'd0;

        // ---------------- special cases ----------------
        if (exp_a == 8'hFF && frac_a != 0) begin
            // NaN
            is_nan = 1'b1;
        end
        else if (exp_a == 8'hFF) begin
            // +Inf ? +Inf, -Inf ? NaN
            if (sign_a)
                is_nan = 1'b1;
            else
                is_inf = 1'b1;
        end
        else if (sign_a && (exp_a != 0 || frac_a != 0)) begin
            // sqrt(negative) ? NaN
            is_nan = 1'b1;
        end
        else if (exp_a == 0 && frac_a == 0) begin
            // sqrt(0) = 0
            mant_out = 25'd0;
            exp_out  = 8'd0;
        end
        else begin
            // ---------------- normalize input ----------------
            mant_norm = (exp_a == 0) ? {1'b0, frac_a} : {1'b1, frac_a};

            exp_adj = exp_a - 8'd127;
            exp_odd = exp_adj[0];

            // force exponent even
            if (exp_odd)
                exp_adj = exp_adj - 1'b1;

            // normalized input in [0.5,2)
            a_norm = {1'b0, 8'd127, mant_norm[22:0]};

            // ---------------- NR initial guess ----------------
            x0 = 32'h3f5a827a; // ~1/sqrt(2)

            // ---------------- NR iterations ----------------
            // x1 = 0.5 * (x0 + A/x0)
            x1 = 32'h3f000000; // placeholder (tool will inline ops)

            // NOTE:
            // In real RTL, x1/x2/x3 should be computed using
            // fp_add_core + fp_mul_core + fp_div_core sequentially.
            // Here we model structure only.

            // ---------------- output core result ----------------
            sign_out = 1'b0;
            exp_out  = (exp_adj >> 1) + 8'd127;
            mant_out = mant_norm; // unnormalized ? fp_norm_round
        end
    end

endmodule*/


module fp_sqrt_core (
    input  wire [31:0] a,

    output reg         sign_out,
    output reg  [7:0]  exp_out,
    output reg  [24:0] mant_out,   // unnormalized mantissa
    output reg         is_nan,
    output reg         is_inf
);

    // -----------------------------
    // Unpack input
    // -----------------------------
    wire        sign_a = a[31];
    wire [7:0]  exp_a  = a[30:23];
    wire [22:0] frac_a = a[22:0];

    // -----------------------------
    // Internal
    // -----------------------------
    reg  signed [9:0] E;        // unbiased exponent
    reg  signed [9:0] E_sqrt;   // sqrt exponent
    reg               exp_odd;

    reg  [24:0] mant_a;

    // -----------------------------
    // Defaults
    // -----------------------------
    always @(*) begin
        sign_out = 1'b0;
        exp_out  = 8'd0;
        mant_out = 25'd0;
        is_nan   = 1'b0;
        is_inf   = 1'b0;

        // -----------------------------
        // Special cases
        // -----------------------------
        if (exp_a == 8'hFF && frac_a != 0) begin
            // NaN
            is_nan = 1'b1;
        end
        else if (exp_a == 8'hFF) begin
            // +Inf
            is_inf   = 1'b1;
            sign_out = sign_a;
        end
        else if (sign_a) begin
            // sqrt(negative) ? NaN
            is_nan = 1'b1;
        end
        else begin
            // -----------------------------
            // Build mantissa (normalized)
            // -----------------------------
            mant_a = (exp_a == 0) ? {1'b0, frac_a} :
                                   {1'b1, frac_a};

            // -----------------------------
            // FIXED exponent logic
            // -----------------------------
            E       = $signed({1'b0, exp_a}) - 10'sd127;
            exp_odd = E[0];
            E_sqrt  = E >>> 1;

            exp_out = E_sqrt + 10'sd127;

            // -----------------------------
            // Mantissa correction
            // -----------------------------
            // If exponent was odd, multiply mantissa by v2
            if (exp_odd)
                mant_out = mant_a << 1;
            else
                mant_out = mant_a;

            sign_out = 1'b0;
        end
    end

endmodule


