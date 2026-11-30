`timescale 1ns/1ps
import tanh_pkg::*;
module tanh_tb;

  logic clk;
  localparam TCLK = 50ns;
  
  tanh_bus tanh_bus(clk);

  tanh tangente (
    .tanh_if(tanh_bus.tg)
  );

  tanh_test testTANH(
    .tanh_if(tanh_bus.test)
  );

  initial begin
    clk = 1'b0;
    forever #(TCLK/2) clk = ~clk;
  end

  // ---------------- Asercion concurrente entrada/salida ----------------
  localparam int TOL_SVA = 2; // Tolerancia en LSB, igual que TOL en el scoreboard

  // Valor esperado (en LSB) con la serie de Taylor, calculada en coma flotante
  function automatic int taylor(int x);
    real r = real'(x) / 256.0;
    return int'((r - r**3 / 3.0 + 2.0 * r**5 / 15.0) * 256.0); // int' redondea
  endfunction

  // 1 si la salida no tiene X/Z y esta dentro de la tolerancia
  function automatic bit valor_ok(int x, logic signed [0:-DATA_WIDTH] y);
    int diff = int'(y) - taylor(x);
    return !$isunknown(y) && diff <= TOL_SVA && diff >= -TOL_SVA;
  endfunction

  // Cuenta los datos correctos
  function automatic void dato_ok();
    checks_sva++;
  endfunction

  // 2 ciclos despues de we, la salida es valida y corresponde con la entrada
  property p_entrada_salida;
    int x;
    @(posedge clk) disable iff (!tanh_bus.rst_n)
    (tanh_bus.we, x = int'(tanh_bus.data_in))
      |-> ##2 (tanh_bus.DataValid && valor_ok(x, tanh_bus.tang_out), dato_ok());
  endproperty

  // $past recupera la entrada de hace 2 ciclos para el mensaje
  a_entrada_salida: assert property (p_entrada_salida)
  else begin
    errores_sva++;
    $error("[SVA] @%0t: *** FALLO ***  x=%0d  esperado=%0d  obtenido=%0d  DataValid=%b", $time,
              $past(tanh_bus.data_in, 2, , @(posedge clk)), taylor(int'($past(tanh_bus.data_in, 2, , @(posedge clk)))),
              $sampled(tanh_bus.tang_out), $sampled(tanh_bus.DataValid));
  end

  // Con el reset activo las salidas valen 0
  property p_reset;
    @(posedge clk) !tanh_bus.rst_n |-> (tanh_bus.DataValid === 1'b0 && tanh_bus.tang_out === '0);
  endproperty

  a_reset: assert property (p_reset)
  else begin
    errores_reset++;
    $error("[SVA] @%0t: *** FALLO RESET ***  DataValid=%b  tang_out=%b", $time,
           $sampled(tanh_bus.DataValid), $sampled(tanh_bus.tang_out));
  end

endmodule
