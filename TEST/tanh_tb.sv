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

endmodule
