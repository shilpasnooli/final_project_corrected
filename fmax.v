module fmax (
    input  wire [31:0] read_data1,
    input  wire [31:0] read_data2,
    output reg  [31:0] maxdata_out
);

    // Unpack
    wire sign1 = read_data1[31];
    wire sign2 = read_data2[31];
    wire [7:0] exp1 = read_data1[30:23];
    wire [7:0] exp2 = read_data2[30:23];
    wire [22:0] man1 = read_data1[22:0];
    wire [22:0] man2 = read_data2[22:0];

    // Special cases
    wire nan1  = (exp1 == 8'hFF) && (man1 != 0);
    wire nan2  = (exp2 == 8'hFF) && (man2 != 0);

    wire zero1 = (exp1 == 8'h00) && (man1 == 0);
    wire zero2 = (exp2 == 8'h00) && (man2 == 0);

    always @(*) begin
        // default
        maxdata_out = read_data1;

        // -------------------------------
        // NaN handling (IEEE-754)
        // -------------------------------
        if (nan1 && nan2)
            maxdata_out = 32'h7FC00000;   // quiet NaN
        else if (nan1)
            maxdata_out = read_data2;
        else if (nan2)
            maxdata_out = read_data1;

        // -------------------------------
        // Signed zero handling
        // max(+0, -0) = +0
        // -------------------------------
        else if (zero1 && zero2)
            maxdata_out = (sign1 & sign2) ? 32'h80000000 : 32'h00000000;

        // -------------------------------
        // Exact equality
        // -------------------------------
        else if (read_data1 == read_data2)
            maxdata_out = read_data1;

        // -------------------------------
        // Different signs
        // -------------------------------
        else if (sign1 != sign2)
            maxdata_out = sign1 ? read_data2 : read_data1;

        // -------------------------------
        // Same sign: magnitude compare
        // -------------------------------
        else begin
            if (exp1 > exp2)
                maxdata_out = sign1 ? read_data2 : read_data1;
            else if (exp1 < exp2)
                maxdata_out = sign1 ? read_data1 : read_data2;
            else begin
                if (man1 > man2)
                    maxdata_out = sign1 ? read_data2 : read_data1;
                else
                    maxdata_out = sign1 ? read_data1 : read_data2;
            end
        end
    end

endmodule

