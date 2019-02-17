module fp_mul_core (
    input  wire [31:0] a,
    input  wire [31:0] b,

    output reg         sign_out,
    output reg  [7:0]  exp_out,
    output reg  [24:0] mant_out,   // unnormalized
    output reg         is_nan,
    output reg         is_inf
);

    // Unpack
    wire sign_a = a[31];
    wire sign_b = b[31];
    wire [7:0] exp_a  = a[30:23];
    wire [7:0] exp_b  = b[30:23];
    wire [22:0] frac_a = a[22:0];
    wire [22:0] frac_b = b[22:0];

    reg [23:0] mant_a, mant_b;
    reg [47:0] mant_mul;
    reg [8:0]  exp_tmp;

    always @(*) begin
        // ---------------- defaults ----------------
        sign_out = 1'b0;
        exp_out  = 8'd0;
        mant_out = 25'd0;
        is_nan   = 1'b0;
        is_inf   = 1'b0;

        mant_a   = 24'd0;
        mant_b   = 24'd0;
        mant_mul = 48'd0;
        exp_tmp  = 9'd0;

        // ---------------- NaN handling ----------------
        if ((exp_a == 8'hFF && frac_a != 0) ||
            (exp_b == 8'hFF && frac_b != 0)) begin
            is_nan = 1'b1;
        end

        // ---------------- Inf handling ----------------
        else if (exp_a == 8'hFF || exp_b == 8'hFF) begin
            if ((exp_a == 8'hFF && frac_a == 0 && exp_b == 0 && frac_b == 0) ||
                (exp_b == 8'hFF && frac_b == 0 && exp_a == 0 && frac_a == 0))
                is_nan = 1'b1;          // Inf × 0
            else begin
                is_inf   = 1'b1;
                sign_out = sign_a ^ sign_b;
            end
        end

        // ---------------- Zero handling ----------------
        else if ((exp_a == 0 && frac_a == 0) ||
                 (exp_b == 0 && frac_b == 0)) begin
            sign_out = sign_a ^ sign_b;
            exp_out  = 8'd0;
            mant_out = 25'd0;
        end

        // ---------------- Normal multiplication ----------------
        else begin
            sign_out = sign_a ^ sign_b;

            mant_a = (exp_a == 0) ? {1'b0, frac_a} : {1'b1, frac_a};
            mant_b = (exp_b == 0) ? {1'b0, frac_b} : {1'b1, frac_b};

            mant_mul = mant_a * mant_b;   // 48 bits

            exp_tmp = exp_a + exp_b - 8'd127;

                    end
mant_out = mant_mul[47:23]; // always raw
exp_out  = exp_tmp;         // no adjustment here
                    
    end

endmodule

