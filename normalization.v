module fp_norm_round (
    input  wire        sign_in,
    input  wire [7:0]  exp_in,
    input  wire [24:0] mant_in,     // unnormalized mantissa
    input  wire [2:0]  rm,           // RISC-V rounding mode
    input  wire        is_nan,
    input  wire        is_inf,
    output reg  [31:0] fp_out
);

    integer i;

    reg [24:0] mant_shift;
    reg [7:0]  exp_tmp;

    reg        guard, round, sticky;
    reg        mantissa_inc;
    reg [24:0] mant_ext;

    always @(*) begin
        // -------------------------
        // Defaults (lint-safe)
        // -------------------------
        fp_out        = 32'd0;
        mant_shift   = mant_in;
        exp_tmp      = exp_in;
        guard        = 1'b0;
        round        = 1'b0;
        sticky       = 1'b0;
        mantissa_inc = 1'b0;
        mant_ext     = 25'd0;

        // =================================================
        // NaN handling (highest priority)
        // =================================================
        if (is_nan) begin
            fp_out = {1'b0, 8'hFF, 23'h400000}; // quiet NaN
        end

        // =================================================
        // Infinity handling
        // =================================================
        else if (is_inf) begin
            fp_out = {sign_in, 8'hFF, 23'd0};
        end

        // =================================================
        // Normal finite numbers
        // =================================================
        else begin
            // -------------------------
            // Normalization
            // -------------------------
            // Case 1: carry-out (10.xxxx)
            if (mant_shift[24]) begin
                sticky     = |mant_shift[0];
                guard      = mant_shift[0];
                mant_shift = mant_shift >> 1;
                exp_tmp    = exp_tmp + 1'b1;
            end
            // Case 2: cancellation (0.xxxx)
            else if (mant_shift[23] == 0 && exp_tmp != 0) begin
                for (i = 0; i < 24; i = i + 1) begin
                    if (mant_shift[23] == 0 && exp_tmp != 0) begin
                        mant_shift = mant_shift << 1;
                        exp_tmp    = exp_tmp - 1'b1;
                    end
                end
            end

            // -------------------------
            // Generate G/R/S bits
            // -------------------------
            guard  = mant_shift[0];
            round  = 1'b0;
            sticky = 1'b0;

            // -------------------------
            // Rounding decision
            // -------------------------
            case (rm)
                3'b000: // RNE
                    mantissa_inc =
                        guard && (round || sticky || mant_shift[0]);

                3'b001: // RTZ
                    mantissa_inc = 1'b0;

                3'b010: // RDN
                    mantissa_inc =
                        sign_in && (guard || round || sticky);

                3'b011: // RUP
                    mantissa_inc =
                        !sign_in && (guard || round || sticky);

                3'b100: // RMM
                    mantissa_inc = guard;

                default:
                    mantissa_inc =
                        guard && (round || sticky || mant_shift[0]);
            endcase

            // -------------------------
            // Apply rounding
            // -------------------------
            mant_ext = mant_shift;

            if (mantissa_inc) begin
                mant_ext = mant_ext + 1'b1;
                if (mant_ext[24]) begin
                    mant_ext = mant_ext >> 1;
                    exp_tmp  = exp_tmp + 1'b1;
                end
            end

            // -------------------------
            // Exponent overflow ? Inf
            // -------------------------
            if (exp_tmp >= 8'hFF) begin
                fp_out = {sign_in, 8'hFF, 23'd0};
            end else begin
                fp_out = {
                    sign_in,
                    exp_tmp,
                    mant_ext[22:0]
                };
            end
        end
    end

endmodule

