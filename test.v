module mux(
    input [31:0] fp_alu_nor,
    input [31:0] fp_alu_no_nor,
    input [31:0] conv_out,
    input [2:0] mux_en,
    output reg [31:0] mux_out

);

//assign mux_out = (mux_en==00)?fp_alu_no_nor:(mux_en==01)?fp_alu_nor:(mux_en==10)?conv_out:31'b0;
    always@(fp_alu_no_nor or fp_alu_nor or conv_out or  mux_en )
            begin
                    if(mux_en == 2'b00)
                    begin
                        mux_out = fp_alu_no_nor;
                    end
                    else if (mux_en == 2'b01)
                    begin
                        mux_out = fp_alu_nor;
                    end
                    else if (mux_en == 2'b10)
                    begin
                        mux_out = conv_out;
                    end
                    else begin
                        mux_out = 16'h0000;
                    end
            end

endmodule


module fp_normalize_round_32bit (
    input  wire [31:0] alu_out,   // ONLY 32-bit IEEE input
    input  wire [2:0]  rm, 
    input  [2:0] sel_mode // rounding mode
    output reg  [31:0] fp_out
);

    // ------------------------------------------------
    // Extract IEEE fields
    // ------------------------------------------------
    wire        sign_in;
    wire [7:0]  exp_in;
    wire [22:0] frac_in;

    assign sign_in = alu_out[31];
    assign exp_in  = alu_out[30:23];
    assign frac_in = alu_out[22:0];

    // ------------------------------------------------
    // Internal extended mantissa with GRS
    // ------------------------------------------------
    reg [27:0] mant_ext;  // [26:3]=mant, [2]=G, [1]=R, [0]=S
    reg [23:0] mant;
    reg [7:0]  exp;
    reg        round_up;

    always @(*) begin

          if(sel_mode == 2'b00 || sel_mode == 2'b10)
          begin
        
        // --------------------------------------------
        // Step 1: Add hidden bit, GRS = 0 initially
        // --------------------------------------------
        mant_ext = {1'b1, frac_in, 3'b000};
        mant     = mant_ext[26:3];
        exp      = exp_in;

        // --------------------------------------------
        // Step 2: Rounding decision
        // (GRS are 0 unless a shift happened earlier)
        // --------------------------------------------
        case (rm)
            // RNE
            3'b000: round_up = mant_ext[2] &
                               (mant_ext[1] | mant_ext[0] | mant[0]);

            // RTZ
            3'b001: round_up = 1'b0;

            // RDN
            3'b010: round_up = sign_in & (|mant_ext[2:0]);

            // RUP
            3'b011: round_up = ~sign_in & (|mant_ext[2:0]);

            // RMM
            3'b100: round_up = mant_ext[2];

            default: round_up = 1'b0;
        endcase

        // --------------------------------------------
        // Step 3: Apply rounding
        // --------------------------------------------
        if (round_up) begin
            mant = mant + 1'b1;

            // Mantissa overflow
            if (mant == 24'h1000000) begin
                mant = 24'h800000;
                exp  = exp + 1'b1;
            end
        end

        // --------------------------------------------
        // Step 4: Pack IEEE-754 output
        // --------------------------------------------
        fp_out = {sign_in, exp, mant[22:0]};
    end

        end 

        else begin
            fp_out = alu_out;
        end
endmodule

module fp_top(
    input fp_no_nor;
    
