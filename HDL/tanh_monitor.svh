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
    
    //Coberturas

    // Test ID 5: Dato de entrada fuera de rango (|x| > 45º -> |data_in| > 201)
    covergroup cg_fuera_rango;
        cp_overflow_rango: coverpoint observed_tr.data_in {
            bins bajo_rango  = {[-256:-202]}; // Inferior a -45º (-pi/4)
            bins en_rango    = {[-201:201]};  // Rango nominal [-45º, +45º]
            bins sobre_rango = {[202:255]};   // Superior a +45º (+pi/4)
        }
    endgroup

    // Test ID 6: Casos extremos (-45º, 0º, +45º y valores muy cercanos a 0º)
    covergroup cg_casos_extremos;
        cp_extremos: coverpoint observed_tr.data_in {
            bins menos_45_deg   = {-201};      // -45º (-pi/4)
            bins cerca_cero_neg = {[-10:-1]};  // Valores negativos cercanos a 0º
            bins cero_deg       = {0};         // 0º
            bins cerca_cero_pos = {[1:10]};    // Valores positivos cercanos a 0º
            bins mas_45_deg     = {201};       // +45º (+pi/4)
        }
    endgroup
    
    //Constructor
    function new(virtual tanh_bus tanh_if, mailbox #(tanh_transaction) mbx, event mon2scb_done); //Conectar con enlace fisica al circuito (Cambiat test vif)
        this.vif = tanh_if;                 //Conecta el bus con monitor
        this.mn2sb = mbx;
        this.mon2scb_done = mon2scb_done;
        cg_fuera_rango    = new();
        cg_casos_extremos = new();
    endfunction
    
    task run();
        wait(vif.rst_n == 1'b1); //Esperar reset inicial
        
        forever begin
        @(vif.cb);
        
        if (vif.we == 1'b1 && vif.rst_n == 1'b1) begin
            observed_tr = new();
            observed_tr.data_in = vif.data_in;
            observed_tr.we = vif.we;
            
            //Esperar hasta que el dato sea válido
            do begin
                @(vif.cb);
            end while(vif.cb.DataValid != 1'b1 && vif.rst_n == 1'b1);
            
            if(vif.rst_n == 1'b1) begin
                observed_tr.tang_out = vif.cb.tang_out;
                observed_tr.DataValid = vif.cb.DataValid;
                cg_fuera_rango.sample();
                cg_casos_extremos.sample();
                mn2sb.put(observed_tr); //Envia el dato leido de la salida del circuito y el de entrada
                $display("[MONITOR] @%0t: Transferencia enviada al SCB: data_in = %h, tang_out = %h", $time, observed_tr.data_in, observed_tr.tang_out);
                @mon2scb_done;
            end
        end
        end
    endtask
    
endclass: Monitor
