module fle (
    input  wire [31:0] read_data1,
    input  wire [31:0] read_data2,
    output reg  [31:0] leqdata_out
);

    wire sign1, sign2;
    wire [7:0] exp1, exp2;
    wire [22:0] man1, man2;

    wire nan1, nan2;

    assign sign1 = read_data1[31];
    assign sign2 = read_data2[31];
    assign exp1  = read_data1[30:23];
    assign exp2  = read_data2[30:23];
    assign man1  = read_data1[22:0];
    assign man2  = read_data2[22:0];

    assign nan1 = (exp1 == 8'hFF) && (man1 != 0);
    assign nan2 = (exp2 == 8'hFF) && (man2 != 0);

    always @(*) begin
        // default FALSE
        leqdata_out = 32'd0;

        // NaN ? false
        if (nan1 || nan2) begin
            leqdata_out = 32'd0;
        end
        // Equal (+0 == -0 also covered)
        else if (read_data1 == read_data2) begin
            leqdata_out = 32'd1;
        end
        // both positive
        else if (!sign1 && !sign2) begin
            if (exp1 < exp2)
                leqdata_out = 32'd1;
            else if (exp1 == exp2)
                leqdata_out = (man1 < man2) ? 32'd1 : 32'd0;
        end
        // both negative (reverse comparison)
        else if (sign1 && sign2) begin
            if (exp1 > exp2)
                leqdata_out = 32'd1;
            else if (exp1 == exp2)
                leqdata_out = (man1 > man2) ? 32'd1 : 32'd0;
        end
        // sign decides
        else if (sign1 && !sign2) begin
            // negative <= positive ? true
            leqdata_out = 32'd1;
        end
        else begin
            // positive <= negative ? false
            leqdata_out = 32'd0;
        end
    end

endmodule
