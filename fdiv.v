module fp_div_core (
    input  wire [31:0] a,
    input  wire [31:0] b,

    output reg         sign_out,
    output reg  [7:0]  exp_out,
    output reg  [24:0] mant_out,   // unnormalized mantissa
    output reg         is_nan,
    output reg         is_inf
);

    // ---------------- unpack ----------------
    wire sign_a = a[31];
    wire sign_b = b[31];
    wire [7:0] exp_a  = a[30:23];
    wire [7:0] exp_b  = b[30:23];
    wire [22:0] frac_a = a[22:0];
    wire [22:0] frac_b = b[22:0];

    // ---------------- internal ----------------
    reg [23:0] mant_a, mant_b;
    reg [31:0] x0, x1, x2;       // reciprocal approximations
    reg [31:0] bx, two_minus_bx;
    reg [47:0] mul_tmp;
    reg [8:0]  exp_tmp;

    // ---------------- constants ----------------
    localparam [31:0] FP_ONE = 32'h3F800000; // 1.0
    localparam [31:0] FP_TWO = 32'h40000000; // 2.0

    always @(*) begin
        // ---------------- defaults ----------------
        sign_out = 1'b0;
        exp_out  = 8'd0;
        mant_out = 25'd0;
        is_nan   = 1'b0;
        is_inf   = 1'b0;

        mant_a   = 24'd0;
        mant_b   = 24'd0;
        x0       = 32'd0;
        x1       = 32'd0;
        x2       = 32'd0;
        bx       = 32'd0;
        two_minus_bx = 32'd0;
        mul_tmp  = 48'd0;
        exp_tmp  = 9'd0;

        // ---------------- special cases ----------------
        if ((exp_a == 8'hFF && frac_a != 0) ||
            (exp_b == 8'hFF && frac_b != 0)) begin
            is_nan = 1'b1;
        end
        else if (exp_b == 8'hFF) begin
            // finite / inf = 0
            sign_out = sign_a ^ sign_b;
            exp_out  = 8'd0;
            mant_out = 25'd0;
        end
        else if (exp_b == 0 && frac_b == 0) begin
            // divide by zero
            is_inf   = 1'b1;
            sign_out = sign_a ^ sign_b;
        end
        else if (exp_a == 8'hFF) begin
            is_inf   = 1'b1;
            sign_out = sign_a ^ sign_b;
        end
        else begin
            // ---------------- sign & exponent ----------------
            sign_out = sign_a ^ sign_b;
            exp_tmp  = exp_a - exp_b + 8'd127;

            // ---------------- mantissas ----------------
            mant_a = (exp_a == 0) ? {1'b0, frac_a} : {1'b1, frac_a};
            mant_b = (exp_b == 0) ? {1'b0, frac_b} : {1'b1, frac_b};

            // ---------------- initial reciprocal (x0) ----------------
            // Simple constant approximation (good enough for SP with 2 NR iters)
            x0 = 32'h3F800000; // 1.0 (coarse seed)

            // ---------------- NR iteration 1 ----------------
            // bx = B * x0
            mul_tmp = mant_b * {1'b1, x0[22:0]};
            bx = {1'b0, 8'd127, mul_tmp[46:24]};

            // 2 - bx
            two_minus_bx = FP_TWO - bx;

            // x1 = x0 * (2 - bx)
            mul_tmp = {1'b1, x0[22:0]} * {1'b1, two_minus_bx[22:0]};
            x1 = {1'b0, 8'd127, mul_tmp[46:24]};

            // ---------------- NR iteration 2 ----------------
            mul_tmp = mant_b * {1'b1, x1[22:0]};
            bx = {1'b0, 8'd127, mul_tmp[46:24]};
            two_minus_bx = FP_TWO - bx;

            mul_tmp = {1'b1, x1[22:0]} * {1'b1, two_minus_bx[22:0]};
            x2 = {1'b0, 8'd127, mul_tmp[46:24]};

            // ---------------- A * (1/B) ----------------
            mul_tmp = mant_a * {1'b1, x2[22:0]};

            // leave normalization to fp_norm_round
            if (mul_tmp[47]) begin
                mant_out = mul_tmp[47:23];
                exp_out  = exp_tmp[7:0] + 1'b1;
            end else begin
                mant_out = mul_tmp[46:22];
                exp_out  = exp_tmp[7:0];
            end
        end
    end

endmodule

