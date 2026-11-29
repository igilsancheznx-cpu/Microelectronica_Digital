import tanh_pkg::*;
program automatic tanh_test(
    tanh_bus.test tanh_if
);

tanh_transaction tr;

initial begin
    tr = new();

    $stop;

end






endprogram
