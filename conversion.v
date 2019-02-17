module conver (
    input  wire        cvt_en,
    input  wire        wb_fp_en,     // INT -> FLOAT
    input  wire        wb_int_en,    // FLOAT -> INT
    input  wire        is_unsigned,
    input  wire [2:0]  rm,           // RISC-V rounding mode
    input  wire [31:0] rs1,
    output reg  [31:0] rd
);

    integer i;

    // -------------------------
    // INT -> FLOAT signals
    // -------------------------
    reg        sign_i2f;
    reg [31:0] abs_val;
    reg [7:0]  exponent;
    reg [22:0] mantissa;
    reg [23:0] mantissa_ext;   // <<< FIX: extended mantissa
    reg [31:0] shifted;
    reg        guard, round_bit, sticky;
    reg        mantissa_inc;

    // -------------------------
    // FLOAT -> INT signals
    // -------------------------
    reg        sign_f2i;
    reg [7:0]  exp;
    reg [22:0] frac;
    reg [31:0] mantissa_f2i;
    reg [31:0] value;
    integer    shift;
    reg        is_inf, is_nan;

    always @(*) begin
        // -------------------------
        // Defaults (lint-safe)
        // -------------------------
        rd            = 32'd0;

        sign_i2f      = 1'b0;
        abs_val       = 32'd0;
        exponent      = 8'd0;
        mantissa      = 23'd0;
        mantissa_ext  = 24'd0;
        shifted       = 32'd0;
        guard         = 1'b0;
        round_bit     = 1'b0;
        sticky        = 1'b0;
        mantissa_inc  = 1'b0;

        sign_f2i      = 1'b0;
        exp           = 8'd0;
        frac          = 23'd0;
        mantissa_f2i  = 32'd0;
        value         = 32'd0;
        shift         = 0;
        is_inf        = 1'b0;
        is_nan        = 1'b0;

        if (cvt_en) begin

            // =================================================
            // INT -> FLOAT (with rounding)
            // =================================================
            if (wb_fp_en) begin
                if (rs1 == 0) begin
                    rd = 32'd0;
                end else begin
                    // Sign & absolute value
                    if (!is_unsigned && rs1[31]) begin
                        sign_i2f = 1'b1;
                        abs_val  = -rs1;
                    end else begin
                        sign_i2f = 1'b0;
                        abs_val  = rs1;
                    end

                    // Leading one detection
                    for (i = 31; i >= 0; i = i - 1) begin
                        if (abs_val[i]) begin
                            exponent = i + 127;
                            shifted  = abs_val << (31 - i);
                            i = -1; // break
                        end
                    end

                    // Mantissa and rounding bits
                    mantissa   = shifted[30:8];
                    guard      = shifted[7];
                    round_bit  = shifted[6];
                    sticky     = |shifted[5:0];

                    // Rounding decision
                    case (rm)
                        3'b000: mantissa_inc =
                            guard && (round_bit || sticky || mantissa[0]); // RNE
                        3'b001: mantissa_inc = 1'b0;                       // RTZ
                        3'b010: mantissa_inc =
                            sign_i2f && (guard || round_bit || sticky);     // RDN
                        3'b011: mantissa_inc =
                            !sign_i2f && (guard || round_bit || sticky);    // RUP
                        3'b100: mantissa_inc = guard;                      // RMM
                        default: mantissa_inc =
                            guard && (round_bit || sticky || mantissa[0]); // RNE
                    endcase

                    // ---------- FIXED ROUNDING ----------
                    if (mantissa_inc) begin
                        mantissa_ext = {1'b0, mantissa} + 1'b1;

                        if (mantissa_ext[23]) begin
                            mantissa = 23'd0;
                            exponent = exponent + 1'b1;
                        end else begin
                            mantissa = mantissa_ext[22:0];
                        end
                    end

                    rd = {sign_i2f, exponent, mantissa};
                end
            end

            // =================================================
            // FLOAT -> INT (NaN / Inf safe)
            // =================================================
            else if (wb_int_en) begin
                sign_f2i = rs1[31];
                exp      = rs1[30:23];
                frac     = rs1[22:0];

                is_inf = (exp == 8'hFF) && (frac == 0);
                is_nan = (exp == 8'hFF) && (frac != 0);

                if (is_nan) begin
                    rd = 32'd0;
                end
                else if (is_inf) begin
                    if (!is_unsigned)
                        rd = sign_f2i ? 32'h8000_0000 : 32'h7FFF_FFFF;
                    else
                        rd = sign_f2i ? 32'd0 : 32'hFFFF_FFFF;
                end
                else if (exp == 0 && frac == 0) begin
                    rd = 32'd0;
                end
                else begin
                    mantissa_f2i = {1'b1, frac};
                    shift = exp - 127;

                    if (shift >= 23)
                        value = mantissa_f2i << (shift - 23);
                    else if (shift >= 0)
                        value = mantissa_f2i >> (23 - shift);
                    else
                        value = 32'd0;

                    if (!is_unsigned)
                        rd = sign_f2i ? -value : value;
                    else
                        rd = sign_f2i ? 32'd0 : value;
                end
            end
        end
    end

endmodule

