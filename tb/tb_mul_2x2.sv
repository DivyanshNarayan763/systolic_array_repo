module tb_mul_2x2;
    logic clk = 1'b0;
    logic rst, start, done;

    logic signed [7:0] a_in [0:1][0:1];
    logic signed [7:0] b_in [0:1][0:1];
    logic signed [31:0] op [0:1][0:1];

    mul_2x2 dut(
        .clk(clk),
        .rst(rst),
        .start(start),
        .a_in(a_in),
        .b_in(b_in),
        .op(op),
        .done(done)
    );

    always #5 clk = ~clk;

    task automatic run_test(
        input logic signed [7:0] a00, a01, a10, a11,
        input logic signed [7:0] b00, b01, b10, b11,
        input logic signed [31:0] exp00, exp01, exp10, exp11
    );
        @(negedge clk);
        a_in[0][0] = a00;
        a_in[0][1] = a01;
        a_in[1][0] = a10;
        a_in[1][1] = a11;

        b_in[0][0] = b00;
        b_in[0][1] = b01;
        b_in[1][0] = b10;
        b_in[1][1] = b11;

        start = 1'b1;

        //The next rising edge clears the PEs and starts phase 0
        @(negedge clk);
        start = 1'b0;

        //Four rising edges process phases 0, 1, 2, and 3
        for(int edge_num = 1; edge_num <= 4; edge_num++) begin
            @(negedge clk);

            if(edge_num < 4 && done !== 1'b0)
                $fatal(1, "done went high before calculation edge 4");

            if(edge_num == 4 && done !== 1'b1)
                $fatal(1, "done did not go high after calculation edge 4");
        end

        if(op[0][0] !== exp00 || op[0][1] !== exp01 ||
           op[1][0] !== exp10 || op[1][1] !== exp11) begin
            $fatal(1,
                "Wrong result: got [%0d %0d; %0d %0d], expected [%0d %0d; %0d %0d]",
                op[0][0], op[0][1], op[1][0], op[1][1],
                exp00, exp01, exp10, exp11);
        end

        $display("PASS: [%0d %0d; %0d %0d]",
                 op[0][0], op[0][1], op[1][0], op[1][1]);

        @(negedge clk);
        if(done !== 1'b0)
            $fatal(1, "done should pulse for only one clock");
    endtask

    initial begin
        rst = 1'b1;
        start = 1'b0;

        foreach(a_in[i,j])
            a_in[i][j] = 8'sd0;

        foreach(b_in[i,j])
            b_in[i][j] = 8'sd0;

        repeat(2) @(negedge clk);
        rst = 1'b0;

        //A = [1 2; 3 4], B = [5 6; 7 8]
        run_test(1, 2, 3, 4,
                 5, 6, 7, 8,
                 19, 22, 43, 50);

        //A = [-1 2; 3 -4], B = [5 -6; -7 8]
        run_test(-1, 2, 3, -4,
                  5, -6, -7, 8,
                 -19, 22, 43, -50);

        $display("PASS: both 2x2 matrix multiplications completed");
        $finish;
    end
endmodule