module ALU_serial_7bits (
    input        clk,
    input        rst,       // activo en 0
    input        bit_in,
    input  [2:0] op,
    output reg [6:0] data_out,
    output reg       done
);

reg [6:0] A, B;
reg [2:0] bit_cnt;
reg [1:0] state;

localparam LOAD_A = 2'd0;
localparam LOAD_B = 2'd1;
localparam EXEC   = 2'd2;

always @(posedge clk or negedge rst) begin
    if (!rst) begin
        A        <= 7'd0;
        B        <= 7'd0;
        data_out <= 7'd0;
        done     <= 1'b0;
        bit_cnt  <= 3'd0;
        state    <= LOAD_A;
    end else begin
        done <= 1'b0;

        case (state)
            LOAD_A: begin
                A[bit_cnt] <= bit_in;   // LSB primero
                if (bit_cnt == 3'd6) begin
                    bit_cnt <= 3'd0;
                    state   <= LOAD_B;
                end else begin
                    bit_cnt <= bit_cnt + 1'b1;
                end
            end

            LOAD_B: begin
                B[bit_cnt] <= bit_in;   // LSB primero
                if (bit_cnt == 3'd6) begin
                    bit_cnt <= 3'd0;
                    state   <= EXEC;
                end else begin
                    bit_cnt <= bit_cnt + 1'b1;
                end
            end

            EXEC: begin
                case (op)
                    3'b000: data_out <= A + B;   // suma
                    3'b001: data_out <= A & B;   // AND
                    3'b010: data_out <= A | B;   // OR
                    3'b011: data_out <= A ^ B;   // XOR
                    3'b100: data_out <= A - B;   // resta
                    default: data_out <= 7'd0;
                endcase

                done    <= 1'b1;
                A       <= 7'd0;
                B       <= 7'd0;
                bit_cnt <= 3'd0;
                state   <= LOAD_A;
            end

            default: begin
                A        <= 7'd0;
                B        <= 7'd0;
                data_out <= 7'd0;
                done     <= 1'b0;
                bit_cnt  <= 3'd0;
                state    <= LOAD_A;
            end
        endcase
    end
end

endmodule
