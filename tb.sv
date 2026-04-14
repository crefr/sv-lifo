`timescale 1ns/1ps

module tb # (
    parameter WIDTH = 16,
    parameter DEPTH = 8
);
    localparam CLK_PERIOD = 10;
    localparam RANDOM_TESTS_NUM = 10000;

    // wires for DUT
    logic                clk_i;
    logic                rst_i;
    logic                write_i;
    logic                read_i;
    logic [WIDTH - 1: 0] wr_data_i;

    logic [WIDTH - 1: 0] rd_data_o;
    logic                buf_full_o;
    logic                buf_empty_o;

    // model of LIFO
    logic [WIDTH - 1: 0] lifo_model [$];

    lifo # (
        .WIDTH ( WIDTH ),
        .DEPTH ( DEPTH )
    ) DUT (
        .* // -_-
    );

    initial begin
        $dumpvars;
    end

    // clock generation
    initial begin
        clk_i = '0;
        forever
            # (CLK_PERIOD / 2) clk_i = ~clk_i;
    end

    // init
    initial begin
        read_i  <= '0;
        write_i <= '0;

        lifo_model = {};

        rst_i <= '0;
        @(posedge clk_i);
        rst_i   <= '1;
        @(posedge clk_i);
        @(posedge clk_i);
        rst_i <= '0;
        @(posedge clk_i);
    end

    // read_i generation
    initial begin
        // wait for reset
        @(posedge rst_i);
        @(negedge rst_i);
        @(posedge clk_i);

        repeat(RANDOM_TESTS_NUM) begin
            read_i <= '1;
            @(posedge clk_i);

            if (lifo_model.size() == 0) begin
                if (~buf_empty_o)
                    $error("expected buf_empty_o = 1");
            end
            else begin
                logic [WIDTH - 1: 0] popped;
                popped = lifo_model.pop_back();
                if (popped !== rd_data_o) begin
                    $error("rd_data mismatch: expected %h, got %h", popped, rd_data_o);
                    $finish;
                end
            end

            read_i <= '0;
            @(posedge clk_i);

            repeat ( $urandom_range(0, 1) )
                @(posedge clk_i);
        end
    end

    logic [WIDTH - 1: 0] random_data;

    // write_i and wr_data_i generation
    initial begin
        // wait for reset
        @(posedge rst_i);
        @(negedge rst_i);
        @(posedge clk_i);

        repeat(RANDOM_TESTS_NUM) begin
            write_i <= '1;

            random_data = $urandom_range(0, (1 << WIDTH) - 1);
            wr_data_i <= random_data;
            @(posedge clk_i);

            write_i <= '0;

            @(posedge clk_i);

            if (lifo_model.size() < DEPTH)
                lifo_model.push_back(random_data);

            repeat ( $urandom_range(0, 1) )
                @(posedge clk_i);
        end

        @(posedge clk_i);
        $finish;
    end

    // buf_full_o validation
    always @(posedge clk_i) begin
        if (lifo_model.size() == DEPTH && !buf_full_o)
            $error("expected buf_full_o = 1");
    end

endmodule
