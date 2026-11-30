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

  // ---------------- Aserciones concurrentes ----------------
  localparam int TOL_SVA = 2; // Tolerancia en LSB, igual que en el scoreboard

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

  function automatic void dirigido_ok(int x, int y);
    checks_sva++;
    $display("[SVA] @%0t: DIRIGIDO OK.  x=%0d  esperado=%0d  obtenido=%0d", $time, x, taylor(x), y);
  endfunction

  // Test 3 del plan: con el reset activo las salidas valen 0
  property p_reset;
    @(posedge clk) !tanh_bus.rst_n |-> (tanh_bus.DataValid === 1'b0 && tanh_bus.tang_out === '0);
  endproperty

  a_reset: assert property (p_reset)
  else begin
    errores_sva++;
    $error("[SVA] @%0t: RESET *** FALLO ***  DataValid=%b  tang_out=%b", $time, $sampled(tanh_bus.DataValid), $sampled(tanh_bus.tang_out));
  end

  // Test 4 del plan: DataValid se activa justo 2 ciclos despues de we, con el valor esperado
  property p_dato_valido;
    int x;
    @(posedge clk) disable iff (!tanh_bus.rst_n)
    (tanh_bus.we && dirigidos_activos, x = int'(tanh_bus.data_in))
      |-> ##1 !tanh_bus.DataValid
          ##1 (tanh_bus.DataValid && valor_ok(x, tanh_bus.tang_out), dirigido_ok(x, int'(tanh_bus.tang_out)));
  endproperty

  // El driver mantiene data_in hasta el dato siguiente, por eso se puede mostrar aqui
  a_dato_valido: assert property (p_dato_valido)
  else begin
    errores_sva++;
    $error("[SVA] @%0t: DIRIGIDO *** FALLO ***  x=%0d  esperado=%0d  obtenido=%0d  DataValid=%b", $time, $sampled(tanh_bus.data_in),
           taylor(int'($sampled(tanh_bus.data_in))), $sampled(tanh_bus.tang_out), $sampled(tanh_bus.DataValid));
  end

endmodule
