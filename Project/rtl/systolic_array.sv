module systolic_array #(
    parameter N = 4,
    parameter DATA_WIDTH = 8,
    parameter ACC_WIDTH = 32
)(
    input logic clk,
    input logic rst_n,
    input logic signed [DATA_WIDTH-1:0] act_in [N],
    input logic signed [DATA_WIDTH-1:0] weight_in [N],
    input logic act_in_valid [N],
    input logic weight_in_valid [N],
    input logic clear_acc,
    input logic acc_done,

    output logic signed [ACC_WIDTH-1:0] acc_out [N][N],
    output logic acc_out_valid [N][N]
);

    logic signed [DATA_WIDTH-1:0] act_link [N][N+1]; // Horizontal activation connections
    logic signed [DATA_WIDTH-1:0] weight_link [N+1][N]; // Vertical weight connections
    
    logic act_valid_link [N][N+1];
    logic weight_valid_link [N+1][N];

    // Connect external inputs to array boundaries

generate
    for (genvar i = 0; i < N; i++) begin

      assign act_link[i][0] = act_in[i];
      assign act_valid_link[i][0] = act_in_valid[i];
      
      assign weight_link[0][i] = weight_in[i];
      assign weight_valid_link[0][i] = weight_in_valid[i];

    end
endgenerate

generate
    for(genvar i = 0 ; i < N ; i++) begin : ROW
        for(genvar j =0 ; j< N ; j++) begin : COL
            pe #(
                .DATA_WIDTH(DATA_WIDTH),
                .ACC_WIDTH(ACC_WIDTH)
            ) pe_inst (
                .clk(clk),
                .rst_n(rst_n),
                .clear_acc(clear_acc),
                
                .act_in(act_link[i][j]),
                .weight_in(weight_link[i][j]),
                
                .act_in_valid(act_valid_link[i][j]),
                .weight_in_valid(weight_valid_link[i][j]),

                .act_out(act_link[i][j+1]),
                .weight_out(weight_link[i+1][j]), //pe(0,0) is for the external input

                .act_out_valid(act_valid_link[i][j+1]),
                .weight_out_valid(weight_valid_link[i+1][j]),

                .acc_done(acc_done),
                .acc_out(acc_out[i][j]),
                .acc_out_valid(acc_out_valid[i][j])
            );

        end
    end
endgenerate


endmodule
