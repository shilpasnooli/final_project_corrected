module flt (
    input  wire [31:0] read_data1,
    input  wire [31:0] read_data2,
    output reg  [31:0] ltdata_out
);

    wire sign1, sign2;
    wire [7:0] exponent1, exponent2;
    wire [22:0] mantissa1, mantissa2;

    wire nan1, nan2;

    assign sign1     = read_data1[31];
    assign sign2     = read_data2[31];
    assign exponent1 = read_data1[30:23];
    assign exponent2 = read_data2[30:23];
    assign mantissa1 = read_data1[22:0];
    assign mantissa2 = read_data2[22:0];

    assign nan1 = (exponent1 == 8'hFF) && (mantissa1 != 0);
    assign nan2 = (exponent2 == 8'hFF) && (mantissa2 != 0);

    always @(*) begin
        // default = FALSE
        ltdata_out = 32'd0;

        // NaN ? always false
        if (nan1 || nan2) begin
            ltdata_out = 32'd0;
        end
        // Equal ? false
        else if (read_data1 == read_data2) begin
            ltdata_out = 32'd0;
        end
        // both positive
        else if (!sign1 && !sign2) begin
            if (exponent1 < exponent2)
                ltdata_out = 32'd1;
            else if (exponent1 == exponent2)
                ltdata_out = (mantissa1 < mantissa2) ? 32'd1 : 32'd0;
        end
        // both negative (reverse compare)
        else if (sign1 && sign2) begin
            if (exponent1 > exponent2)
                ltdata_out = 32'd1;
            else if (exponent1 == exponent2)
                ltdata_out = (mantissa1 > mantissa2) ? 32'd1 : 32'd0;
        end
        // sign decides
        else if (sign1 && !sign2) begin
            ltdata_out = 32'd1;
        end
        else begin
            ltdata_out = 32'd0;
        end
    end
endmodule
