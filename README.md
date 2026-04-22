# ALU serial de 7 bits

Este proyecto implementa una ALU de 7 bits con entrada serial y salida paralela.

## Operaciones soportadas
- 000 -> suma
- 001 -> AND
- 010 -> OR
- 011 -> XOR
- 100 -> resta

## Interfaz
- `clk`
- `rst` activo en bajo
- `bit_in`
- `op[2:0]`
- `data_out[6:0]`
- `done`

## Funcionamiento
Primero ingresan 7 bits del operando A y luego 7 bits del operando B, ambos en formato serial LSB primero.  
Al finalizar la carga, la ALU ejecuta la operación seleccionada por `op` y entrega el resultado en paralelo por `data_out`, activando `done`.

## Simulación
Herramientas usadas:
- Icarus Verilog
- GTKWave

Comandos:
```bash
iverilog -o alu_sim tb/alu_tb.v src/ALU_serial_7bits.v
vvp alu_sim
gtkwave alu.vcd
