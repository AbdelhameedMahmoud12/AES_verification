module top;
    import uvm_pkg::*;
    import aes_pkg::*;
    import pack_1::*;
    `include "uvm_macros.svh"

    // ============================
    // Clock Generation (100 MHz)
    // ============================
    bit clk;
    always #5 clk = ~clk;  // 10 ns period

    // ============================
    // Interface Instantiation
    // ============================
    intf aes_if (.clk(clk));

    // ============================
    // DUT Instantiation
    // ============================
    AES_Encrypt dut (
        .in  (aes_if.in),
        .key (aes_if.key),
        .out (aes_if.out)
    );

    // ============================
    // UVM Config & Run
    // ============================
    initial begin
        uvm_config_db#(virtual intf)::set(null, "*", "vif", aes_if);
        run_test();
    end

endmodule
