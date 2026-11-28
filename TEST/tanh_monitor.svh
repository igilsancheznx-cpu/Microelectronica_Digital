`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 27.11.2026 11:37:31
// Design Name: 
// Module Name: tanh_monitor
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////
import tg_pkg::*;

class Monitor #(parameter int LATENCY = 2);

    virtual tangente_bus.test vif; //Cambiar tanh_if segun el nombre del archivo de la clase interface y despues del punto por el modport
    
    transaction dato_leido; //Tiene el mismo tamaño que la variable de la clase transaction
    
    int contador_OK = 0;
    int contador_fail = 0;
    
    //Constructor
    function new(virtual tangente_bus.test memif); //Conectar con enlace fisica al circuito (Cambiat test vif)
        this.vif = memif; //Conecta el bus con monitor
        this.dato_leido = new(); //Crear el objeto donde monitor guarda los datos
    endfunction
    
    task run();
        logic signed [0:-8] y_final;
        real x_real, valor_esperado, valor_actual, error;
    
        wait(vif.rst == 1); //Esperar reset inicial
        
        forever begin
        @(vif.cb);
        
        if (vif.we == 1'b1 && vif.rst_n == 1'b1) begin
            this.dato_leido = vif.data.in;
            x_real = real(this.dato_leido)/(2**DATA_WIDTH)
        
            repeat(LATENCY)@(vif.cb); //Hay 2 registros por lo que hay que esperar hasta que llegue el resultado
            
            y_final = vif.cb.tang_out;
            valor_actual = real'(y_final) / (2.0 ** DATA_WIDTH);
            
            valor_esperado = $tanh(x_real); //Calculo de tangente esperado
            
            if (valor_esperado != 0.0) begin
                error = ((valor_actual-valor_esperado)/valor_esperado)*100;
            end else begin
                error = valor_actual - valor_esperado)*100;
            end
            
            if (error < 0.0) begin
                error = -error;
            end
            
            if (error < 5.0) begin
                contador_OK++;
                $display("[OK]   t=%0t | x=%f | y_dut=%f | y_ref=%f | error=%0.2f%%",
                $time, x_real, valor_actual, valor_esperado, error);
            end else begin
                contador_fail++;
                $error("[FAIL] t=%0t | x=%f | y_dut=%f | y_ref=%f | error=%0.2f%% (>= 5%%)",
                $time, x_real, valor_actual, valor_esperado, error);
        end
            
        end
    endtask
    
endclass: Monitor
