`timescale 1ns/1ps

module alu_tb;

reg clk;
reg rst;
reg bit_in;
reg [2:0] op;

wire [6:0] data_out;
wire done;

// Instancia
ALU_serial_7bits uut (
    .clk(clk),
    .rst(rst),
    .bit_in(bit_in),
    .op(op),
    .data_out(data_out),
    .done(done)
);

// Clock
initial clk = 0;
always #5 clk = ~clk;

// Enviar operando LSB primero
// Se asume que esta tarea se llama justo después de un negedge
task send_operand;
    input [6:0] val;
    integer i;
    begin
        for (i = 0; i < 7; i = i + 1) begin
            bit_in = val[i];      // poner el bit con tiempo antes del posedge
            @(posedge clk);       // DUT lo captura aquí
            @(negedge clk);       // volver a zona segura
        end
    end
endtask

task wait_done;
    begin
        @(posedge done);
        @(negedge clk);
        bit_in = 1'b0;
    end
endtask

task check_result;
    input [6:0] expected;
    input [255:0] name;
    begin
        if (data_out !== expected)
            $display("ERROR en %0s: esperado=%0d obtenido=%0d (bin %b)",
                     name, expected, data_out, data_out);
        else
            $display("OK %0s: resultado=%0d (bin %b)",
                     name, data_out, data_out);
    end
endtask

// VCD
initial begin
    $dumpfile("alu.vcd");
    $dumpvars(0, alu_tb);
end

initial begin
    rst    = 0;
    bit_in = 0;
    op     = 3'b000;

    // reset
    repeat (2) @(negedge clk);
    rst = 1;

    // arrancar en zona segura
    @(negedge clk);

    // SUMA: 5 + 3 = 8
    op = 3'b000;
    send_operand(7'd5);
    send_operand(7'd3);
    wait_done;
    check_result(7'd8, "SUMA");

    // AND: 6 & 3 = 2
    op = 3'b001;
    send_operand(7'd6);
    send_operand(7'd3);
    wait_done;
    check_result(7'd2, "AND");

    // OR: 6 | 3 = 7
    op = 3'b010;
    send_operand(7'd6);
    send_operand(7'd3);
    wait_done;
    check_result(7'd7, "OR");

    // XOR: 6 ^ 3 = 5
    op = 3'b011;
    send_operand(7'd6);
    send_operand(7'd3);
    wait_done;
    check_result(7'd5, "XOR");

    // RESTA: 6 - 3 = 3
    op = 3'b100;
    send_operand(7'd6);
    send_operand(7'd3);
    wait_done;
    check_result(7'd3, "RESTA");

    repeat (4) @(negedge clk);
    $finish;
end

endmodule
