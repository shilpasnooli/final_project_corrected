module fp_add_core (
    input  wire [31:0] a,
    input  wire [31:0] b,

    output reg         sign_out,
    output reg  [7:0]  exp_out,
    output reg  [24:0] mant_out,     // unnormalized mantissa
    output reg         is_nan,
    output reg         is_inf
);

    // Unpack
    wire sign_a = a[31];
    wire sign_b = b[31];
    wire [7:0] exp_a = a[30:23];
    wire [7:0] exp_b = b[30:23];
    wire [22:0] frac_a = a[22:0];
    wire [22:0] frac_b = b[22:0];

    reg [24:0] mant_a, mant_b;
    reg [7:0]  exp_big;
    reg        sign_big;
    reg        sub;

    integer shift;

    always @(*) begin
        // ---------------- defaults ----------------
        sign_out = 1'b0;
        exp_out  = 8'd0;
        mant_out = 25'd0;
        is_nan   = 1'b0;
        is_inf   = 1'b0;

        mant_a = 25'd0;
        mant_b = 25'd0;
        shift  = 0;
        sub    = 0;

        // ---------------- special cases ----------------
        if ((exp_a == 8'hFF && frac_a != 0) ||
            (exp_b == 8'hFF && frac_b != 0)) begin
            is_nan = 1'b1;
        end
        else if (exp_a == 8'hFF) begin
            is_inf   = 1'b1;
            sign_out = sign_a;
        end
        else if (exp_b == 8'hFF) begin
            is_inf   = 1'b1;
            sign_out = sign_b;
        end
        else begin
            // ---------------- build mantissas ----------------
            mant_a = (exp_a == 0) ? {1'b0, frac_a} : {1'b1, frac_a};
            mant_b = (exp_b == 0) ? {1'b0, frac_b} : {1'b1, frac_b};

            // ---------------- align exponents ----------------
            if (exp_a >= exp_b) begin
                exp_big  = exp_a;
                shift    = exp_a - exp_b;
                mant_b   = mant_b >> shift;
                sign_big = sign_a;
            end else begin
                exp_big  = exp_b;
                shift    = exp_b - exp_a;
                mant_a   = mant_a >> shift;
                sign_big = sign_b;
            end

            // ---------------- add or subtract ----------------
            sub = sign_a ^ sign_b;

            if (!sub) begin
                mant_out = mant_a + mant_b;
                sign_out = sign_big;
            end else begin
                if (mant_a >= mant_b) begin
                    mant_out = mant_a - mant_b;
                    sign_out = sign_a;
                end else begin
                    mant_out = mant_b - mant_a;
                    sign_out = sign_b;
                end
            end

            exp_out = exp_big;
        end
    end

endmodule

