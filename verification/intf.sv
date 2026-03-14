interface intf import aes_pkg::*; (input bit clk);

  // DUT-facing signals
  logic [127:0] in;    // plaintext input
  logic [127:0] key;   // encryption key
  logic [127:0] out;   // ciphertext output

  // Handshake signal (driver sets 1 when data is valid)
  logic valid;

  // Clocking block for synchronous driver/monitor
  clocking cb @(posedge clk);
    output in;
    output key;
    output valid;
    input  out;
  endclocking

  // Modport for driver — can drive in/key, read out
  modport DRV (clocking cb, input clk);

  // Modport for monitor — read-only sampling
  modport MON (clocking cb, input clk);

endinterface
