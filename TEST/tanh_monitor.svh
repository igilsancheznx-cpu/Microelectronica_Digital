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
import tanh_pkg::*;
class Monitor #(parameter int LATENCY = 2);

    virtual tanh_bus.test vif; //Cambiar tanh_if segun el nombre del archivo de la clase interface y despues del punto por el modport
    mailbox #(tanh_transaction) mn2sb; //Buzon hacia la clase Scoreboard
    tanh_transaction observed_tr;
    event mon2scb_done;
    
    //Constructor
    function new(virtual tanh_bus tanh_if, mailbox #(tanh_transaction) mbx, event mon2scb_done); //Conectar con enlace fisica al circuito (Cambiat test vif)
        this.vif = tanh_if;                 //Conecta el bus con monitor
        this.mn2sb = mbx;
        this.mon2scb_done = mon2scb_done;
    endfunction
    
    task run();
        wait(vif.rst_n == 1'b1); //Esperar reset inicial
        
        forever begin
        @(vif.cb);
        
        if (vif.we == 1'b1 && vif.rst_n == 1'b1) begin
            observed_tr = new();
            observed_tr.data_in = vif.data_in;
            observed_tr.we = vif.we;
            
            //Esperar hasta que el dato sea v�lido
            do begin
                @(vif.cb);
            end while(vif.cb.DataValid != 1'b1 && vif.rst_n == 1'b1);
            
            if(vif.rst_n == 1'b1) begin
                observed_tr.tang_out = vif.cb.tang_out;
                observed_tr.DataValid = vif.cb.DataValid;
                mn2sb.put(observed_tr); //Envia el dato leido de la salida del circuito y el de entrada
                $display("[MONITOR] @%0t: Transferencia enviada al SCB: data_in = %f, tang_out = %f", $time, real'(observed_tr.data_in) / 256.0, real'(observed_tr.tang_out) / 256.0);
                @mon2scb_done;
            end
        end
        end
    endtask
    
endclass: Monitor
