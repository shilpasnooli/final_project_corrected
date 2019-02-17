module feq (
    input  wire [31:0] read_data1,
    input  wire [31:0] read_data2,
    output reg  [31:0] eqdata_out
);

    wire [7:0] exp1, exp2;
    wire [22:0] man1, man2;

    wire nan1, nan2;
    wire is_zero1, is_zero2;

    assign exp1 = read_data1[30:23];
    assign exp2 = read_data2[30:23];
    assign man1 = read_data1[22:0];
    assign man2 = read_data2[22:0];

    assign nan1 = (exp1 == 8'hFF) && (man1 != 0);
    assign nan2 = (exp2 == 8'hFF) && (man2 != 0);

    assign is_zero1 = (exp1 == 0) && (man1 == 0);
    assign is_zero2 = (exp2 == 0) && (man2 == 0);

    always @(*) begin
        // default = FALSE
        eqdata_out = 32'd0;

        // NaN ? false
        if (nan1 || nan2) begin
            eqdata_out = 32'd0;
        end
        // +0.0 == -0.0
        else if (is_zero1 && is_zero2) begin
            eqdata_out = 32'd1;
        end
        // Exact bitwise equality
        else if (read_data1 == read_data2) begin
            eqdata_out = 32'd1;
        end
        else begin
            eqdata_out = 32'd0;
        end
    end

endmodule
