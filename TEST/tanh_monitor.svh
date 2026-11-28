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
    mailbox #(tg_transaction) mon2scb; //Buzon hacia la clase Scoreboard
    
    //Constructor
    function new(virtual tangente_bus.test memif, mailbox #(tg_transaction) monitor_to_scb); //Conectar con enlace fisica al circuito (Cambiat test vif)
        this.vif = memif; //Conecta el bus con monitor
        this.mon2scb = monitor_to_scb
    endfunction
    
    task run();
        tg_transaction dato_leido;
        wait(vif.rst_n == 1'b1); //Esperar reset inicial
        
        forever begin
        @(vif.cb);
        
        if (vif.we == 1'b1 && vif.rst_n == 1'b1) begin
            dato_leido = new();//Crear siempre objeto nuevo para no pisar el anterior
            dato_leido.rand_x = vif.data_in;
        
            repeat(LATENCY)@(vif.cb); //Hay 2 registros por lo que hay que esperar hasta que llegue el resultado
            
            dato_leido.tang_out = vif.cb.tang_out;
            
            mon2scb.put(dato_leido); //Envia el dato leido de la salida del circuito y el de entrada
            
            
        end
            
    end
    endtask
    
endclass: Monitor
