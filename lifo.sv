module lifo # (
    parameter WIDTH = 16,
    parameter DEPTH = 8
) (
    input                 clk_i,
    input                 rst_i,
    input                 write_i,
    input                 read_i,
    input  [WIDTH - 1: 0] wr_data_i,

    output [WIDTH - 1: 0] rd_data_o,
    output                buf_full_o,
    output                buf_empty_o
);

    logic [DEPTH - 1: 0] [WIDTH - 1: 0] buffer;
    logic            [$clog2(DEPTH): 0] ext_wr_ptr; // extended pointer
    wire         [$clog2(DEPTH) - 1: 0] wr_ptr;  // pointer
    wire         [$clog2(DEPTH) - 1: 0] rd_ptr;

    wire have_read;
    assign have_read = read_i & ~buf_empty_o;

    assign wr_ptr = ext_wr_ptr[$left(ext_wr_ptr) - 1: 0];
    assign rd_ptr = wr_ptr - 'd1;

    assign buf_full_o  = ext_wr_ptr[$clog2(DEPTH)];
    assign buf_empty_o = (ext_wr_ptr == 0);

    // wr_ptr refreshing
    always_ff @(posedge clk_i)
        if (rst_i)
            ext_wr_ptr <= '0;
        else begin
            if (write_i & ~have_read & ~buf_full_o)
                ext_wr_ptr <= ext_wr_ptr + 'd1;
            else
            if (have_read & ~write_i)
                ext_wr_ptr <= ext_wr_ptr - 'd1;
        end

    // reading
    assign rd_data_o = buffer[rd_ptr];

    // writing
    always_ff @(posedge clk_i) begin
        // do not need reset here -_-

        if (write_i & ~have_read & ~buf_full_o)
            buffer[wr_ptr] <= wr_data_i;
        else if (write_i & have_read)
            buffer[wr_ptr - 'd1] <= wr_data_i;
    end

endmodule
