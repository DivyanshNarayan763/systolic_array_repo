module systolic_pe(
    input logic clk, rst, clr,
    input logic signed [7:0] a_in, b_in,
    output logic signed [7:0] a_right, b_down,
    output logic signed [31:0] result
    );
    
    logic signed [15:0] product;
    assign product = a_in * b_in;
    
    always_ff @(posedge clk) begin
        if(rst || clr) begin
            {a_right, b_down} <= 16'b0;
            result <= 32'b0;
        end
        else begin
            a_right <= a_in;
            b_down <= b_in;
            result <= result + {{16{product[15]}}, product};
        end
    end
endmodule