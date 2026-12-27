
module pe_tb;

    parameter DATA_WIDTH = 8;
    parameter ACC_WIDTH = 32;

    logic clk;
    logic rst_n;
    logic clear_acc;
    logic signed [DATA_WIDTH-1:0] act_in;
    logic signed [DATA_WIDTH-1:0] weight_in;
    logic act_in_valid;
    logic weight_in_valid;
    logic acc_done;

    logic signed [DATA_WIDTH-1:0] act_out;
    logic signed [DATA_WIDTH-1:0] weight_out;
    logic signed [ACC_WIDTH-1:0] acc_out;

    logic act_out_valid;
    logic weight_out_valid;
    logic acc_out_valid;

    pe #(
        .DATA_WIDTH(DATA_WIDTH),
        .ACC_WIDTH(ACC_WIDTH)
    ) dut (
        .clk(clk),
        .rst_n(rst_n),
        .clear_acc(clear_acc),
        .act_in(act_in),
        .weight_in(weight_in),
        .act_in_valid(act_in_valid),
        .weight_in_valid(weight_in_valid),
        .acc_done(acc_done),
        .act_out(act_out),
        .weight_out(weight_out),
        .acc_out(acc_out),
        .act_out_valid(act_out_valid),
        .weight_out_valid(weight_out_valid),
        .acc_out_valid(acc_out_valid)
    );

    initial begin
        clk = 0;
        forever #5 clk = ~clk; // 100MHz clock
    end

    initial begin
        rst_n = 0;
        clear_acc = 0;
        act_in = 0;
        weight_in = 0;
        act_in_valid = 0;
        weight_in_valid = 0;
        acc_done = 0;

        #1
        if (acc_out == 0)
            $display("RESET TEST: PASS");
        else
            $display("RESET TEST: FAILED");

        #19 rst_n = 1; // Release reset after 20 time units

        // Test case 1: 2 +ve multiplication and accumulation
        act_in = 8'sd3; // Example activation input
        weight_in = 8'sd4; // Example weight input
        act_in_valid = 1;
        weight_in_valid = 1;

        #1
        if (act_out == act_in && weight_out == weight_in &&
            act_out_valid && weight_out_valid)
            $display("FORWARDING TEST: PASS");
        else
            $display("FORWARDING TEST: FAILED");

        #9 act_in_valid = 0; // Deassert valid signals after one clock cycle
        weight_in_valid = 0;

        #10 acc_done = 1; // Indicate accumulation is done

        #1
        if (acc_out_valid && acc_out == 32'sd12)
            $display("TEST 1: PASS");
        else
            $display("TEST 1: FAILED - Actual: %0d", acc_out);

        #9 acc_done = 0; // Deassert acc_done

        // Test case 2: Clear accumulator and perform 2 -ve multiplication and accumulation
        clear_acc = 1;

        #10 clear_acc = 0;

        act_in = -8'sd2; // Another activation input
        weight_in = -8'sd5; // Another weight input
        act_in_valid = 1;
        weight_in_valid = 1;

        #10 act_in_valid = 0;
        weight_in_valid = 0;

        #10 acc_done = 1;

        #1
        if (acc_out_valid && acc_out == 32'sd10)
            $display("TEST 2: PASS");
        else
            $display("TEST 2: FAILED - Actual: %0d", acc_out);

        #9 acc_done = 0;

        //Test case 3: Clear accumulator and perform 1 +ve and 1 -ve multiplication and accumulation
        clear_acc = 1;
        #10 clear_acc = 0;
        act_in = 8'sd3;
        weight_in = -8'sd5;
        act_in_valid = 1;
        weight_in_valid = 1;

        #10 act_in_valid = 0;
        weight_in_valid = 0;

        #10 acc_done = 1;

        #1
        if (acc_out_valid && acc_out == -32'sd15)
            $display("TEST 3: PASS");
        else
            $display("TEST 3: FAILED - Actual: %0d", acc_out);

        #9 acc_done = 0;

        // Test case 4: Clear accumulator and perform 1 -ve and 1 +ve multiplication and accumulation
        clear_acc = 1;
        #10 clear_acc = 0;
        act_in = -8'sd3;
        weight_in = 8'sd5;  
        act_in_valid = 1;
        weight_in_valid = 1;

        #10 act_in_valid = 0;
        weight_in_valid = 0;

        #10 acc_done = 1;

        #1
        if (acc_out_valid && acc_out == -32'sd15)
            $display("TEST 4: PASS");
        else
            $display("TEST 4: FAILED - Actual: %0d", acc_out);

        #9 acc_done = 0;

        //Test case 5 : Accumulation of multiple inputs without clearing accumulator
        clear_acc = 1;
        #10 clear_acc = 0;
        act_in = 8'sd2;
        weight_in = 8'sd3;
        act_in_valid = 1;
        weight_in_valid = 1;

        #10 act_in_valid = 0;
        weight_in_valid = 0;

        #10 act_in = 8'sd1;
        weight_in = 8'sd4;
        act_in_valid = 1;
        weight_in_valid = 1;

        #10 act_in_valid = 0;
        weight_in_valid = 0;

        #10 acc_done = 1;

        #1
        if (acc_out_valid && acc_out == 32'sd10)
            $display("TEST 5: PASS");
        else
            $display("TEST 5: FAILED - Actual: %0d", acc_out);

        #9 acc_done = 0;

        //Test case 6 : Only activation is valid
        clear_acc = 1;
        #10 clear_acc = 0;

        act_in = 8'sd5;
        weight_in = 8'sd4;
        act_in_valid = 1;
        weight_in_valid = 0;

        #10 act_in_valid = 0;

        if (acc_out == 0)
            $display("TEST 6: PASS");
        else
            $display("TEST 6: FAILED - Actual: %0d", acc_out);

        //Test case 7 : Only weight is valid
        weight_in_valid = 1;
        act_in_valid = 0;

        #10 weight_in_valid = 0;

        if (acc_out == 0)
            $display("TEST 7: PASS");
        else
            $display("TEST 7: FAILED - Actual: %0d", acc_out);

        // Finish simulation 
        #50 $finish;
    end

endmodule
