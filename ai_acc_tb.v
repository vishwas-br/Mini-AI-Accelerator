`timescale 1ns / 1ps

module ai_acc_tb;
    reg clk;
    reg rst;
    reg start;

    reg [7:0] x1, x2, x3, x4;
    reg [7:0] w1, w2, w3, w4;

    wire done;
    wire [17:0] result;

    integer expected;
    integer pass_count;
    integer fail_count;
    integer test_num;
    integer i;

  ai_acc DUT (.clk(clk), .rst(rst), .start(start), .done(done), .result(result), .x1(x1), .x2(x2), .x3(x3), .x4(x4), .w1(w1), .w2(w2), .w3(w3), .w4(w4));

    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    task wait_done_timeout;
        integer count;
        begin
            count = 0;

            while(!done && count < 20)
            begin
                @(posedge clk);
                count = count + 1;
            end

            if(count == 20)
            begin
                $display("TIMEOUT ERROR");
                $finish;
            end
        end
    endtask

    task run_test;

        input [7:0] tx1, tx2, tx3, tx4;
        input [7:0] tw1, tw2, tw3, tw4;

        begin

            expected =
                (tx1*tw1) +
                (tx2*tw2) +
                (tx3*tw3) +
                (tx4*tw4);

            @(posedge clk);

            x1 = tx1;
            x2 = tx2;
            x3 = tx3;
            x4 = tx4;

            w1 = tw1;
            w2 = tw2;
            w3 = tw3;
            w4 = tw4;

            start = 1'b1;

            @(posedge clk);

            start = 1'b0;

            wait_done_timeout();

            test_num = test_num + 1;

            if(result == expected)
            begin
                pass_count = pass_count + 1;

                $display(
                    "[PASS] Test=%0d Expected=%0d Result=%0d",
                    test_num,
                    expected,
                    result
                );
            end
            else
            begin
                fail_count = fail_count + 1;

                $display(
                    "[FAIL] Test=%0d Expected=%0d Result=%0d",
                    test_num,
                    expected,
                    result
                );
            end

            @(posedge clk);

        end

    endtask

    initial begin

        pass_count = 0;
        fail_count = 0;
        test_num   = 0;

        rst   = 1;
        start = 0;

        x1 = 0; x2 = 0; x3 = 0; x4 = 0;
        w1 = 0; w2 = 0; w3 = 0; w4 = 0;


        #20;
        rst = 0;

        // All zeros
        run_test(
            8'd0,8'd0,8'd0,8'd0,
            8'd0,8'd0,8'd0,8'd0
        );

        // All ones
        run_test(
            8'd1,8'd1,8'd1,8'd1,
            8'd1,8'd1,8'd1,8'd1
        );

        // Example from specification
        run_test(
            8'd2,8'd3,8'd1,8'd4,
            8'd5,8'd2,8'd7,8'd1
        );

        // Increasing sequence
        run_test(
            8'd10,8'd20,8'd30,8'd40,
            8'd1,8'd2,8'd3,8'd4
        );

        

        // Maximum values
        run_test(
            8'd255,8'd255,8'd255,8'd255,
            8'd255,8'd255,8'd255,8'd255
        );

        // Single active path
        run_test(
            8'd255,8'd0,8'd0,8'd0,
            8'd255,8'd0,8'd0,8'd0
        );

        // Weight only on last input
        run_test(
            8'd0,8'd0,8'd0,8'd255,
            8'd0,8'd0,8'd0,8'd255
        );

        // Alternating values
        run_test(
            8'd255,8'd0,8'd255,8'd0,
            8'd0,8'd255,8'd0,8'd255
        );


        for(i=0; i<100; i=i+1)
        begin

            run_test(
                $random,
                $random,
                $random,
                $random,
                $random,
                $random,
                $random,
                $random
            );

        end

        $display("");
        $display("================================");
        $display("TOTAL TESTS = %0d", test_num);
        $display("PASS        = %0d", pass_count);
        $display("FAIL        = %0d", fail_count);
        $display("================================");

        if(fail_count == 0)
            $display("ALL TESTS PASSED");
        else
            $display("SOME TESTS FAILED");

        #20;
        $finish;

    end
endmodule
