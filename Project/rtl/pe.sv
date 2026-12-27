module pe #(
    parameter DATA_WIDTH = 8, // 8 bits for each input
    parameter ACC_WIDTH = 32 // 8 * 4

)(
    input logic clk,
    input logic rst_n,
    input logic clear_acc,  
    input logic signed [DATA_WIDTH-1:0] act_in,
    input logic signed [DATA_WIDTH-1:0] weight_in,
    input logic act_in_valid,
    input logic weight_in_valid,
    input logic acc_done,

    output logic signed [DATA_WIDTH-1:0] act_out,
    output logic signed [DATA_WIDTH-1:0] weight_out,
    output logic signed [ACC_WIDTH-1:0] acc_out,

    output logic act_out_valid,
    output logic weight_out_valid,
    output logic acc_out_valid
 
);

    logic signed [2*DATA_WIDTH-1:0] multiply_result;
    logic signed [ACC_WIDTH-1:0] extended_result;

    assign extended_result = {
        {(ACC_WIDTH-2*DATA_WIDTH){multiply_result[2*DATA_WIDTH-1]}},
        multiply_result
    };

    assign multiply_result = act_in * weight_in;
    assign act_out = act_in;
    assign weight_out = weight_in;
    assign act_out_valid = act_in_valid;
    assign weight_out_valid = weight_in_valid;
    assign acc_out_valid = acc_done;
    
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
        acc_out <= '0;
        end
         else if (clear_acc) begin
        acc_out <= '0;
        end
        else if (act_in_valid && weight_in_valid) begin
        acc_out <= acc_out + extended_result;
        end
    end

endmodule