module mul_2x2(
    input logic clk, rst, start,
    input logic signed [7:0] a_in[0:1][0:1],
    input logic signed [7:0] b_in[0:1][0:1],
    output logic signed [31:0] op[0:1][0:1],
    output logic done
    );
    
    logic signed [7:0] a00_right, a10_right, b00_down, b01_down;
    logic signed [7:0] a_row0, a_row1;  //outer edge inputs from the left
    logic signed [7:0] b_col0, b_col1;  //outer edge inputs from above
    
    logic running;
    logic [1:0] phase;  //4 phases of the systolic array working, 4 clock edges total
    
    always_comb begin
        a_row0 = 8'b0;
        a_row1 = 8'b0;
        b_col0 = 8'b0;
        b_col1 = 8'b0;
        
        if(running) begin
            case(phase) 
                2'd0: begin
                    a_row0 = a_in[0][0];
                    b_col0 = b_in[0][0];
                end
                2'd1: begin
                    a_row0 = a_in[0][1];
                    a_row1 = a_in[1][0];
                    b_col0 = b_in[1][0];
                    b_col1 = b_in[0][1];
                end
                2'd2: begin
                    a_row1 = a_in[1][1];    //a_row0 is 0
                    b_col1 = b_in[1][1];    //b_col0 is 0
                end
                default: begin  //2'd3 phase requires no new inputs to outer edges since PE11 uses shifted in values to finish calc
                end
            endcase
        end
    end
    
    always_ff @(posedge clk) begin
        if(rst) begin
            phase <= 2'b0;
            running <= 1'b0;
            done <= 1'b0;
        end
        else begin
            done <= 1'b0;
            if(start) begin
                running <= 1'b1;
                phase <= 2'b0;
            end
            else if(running) begin
                if(phase==2'd3) begin
                    done <= 1'b1;
                    running <= 1'b0;
                end
                else phase <= phase+1;
            end
        end
    end 
       
    systolic_pe pe00(
        .clk(clk),
        .rst(rst),
        .clr(start),
        .a_in(a_row0),
        .b_in(b_col0),
        .a_right(a00_right),
        .b_down(b00_down),
        .result(op[0][0])
    );
    
    systolic_pe pe01(
        .clk(clk),
        .rst(rst),
        .clr(start),
        .a_in(a00_right),
        .b_in(b_col1),
        .a_right(),
        .b_down(b01_down),
        .result(op[0][1])
    );
    
    systolic_pe pe10(
        .clk(clk),
        .rst(rst),
        .clr(start),
        .a_in(a_row1),
        .b_in(b00_down),
        .a_right(a10_right),
        .b_down(),
        .result(op[1][0])
    );
    
    systolic_pe pe11(
        .clk(clk),
        .rst(rst),
        .clr(start),
        .a_in(a10_right),
        .b_in(b01_down),
        .a_right(),
        .b_down(),
        .result(op[1][1])
    );
endmodule