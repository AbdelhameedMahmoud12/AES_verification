class my_monitor extends uvm_monitor;

    `uvm_component_utils(my_monitor)

    virtual intf vif;
    uvm_analysis_port #(my_sequence_item) mon_ap;

    function new(string name = "my_monitor", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        mon_ap = new("mon_ap", this);
        if (!uvm_config_db#(virtual intf)::get(this, "", "vif", vif))
            `uvm_fatal(get_type_name(), "Failed to get virtual interface from config_db")
    endfunction

    task run_phase(uvm_phase phase);
        forever begin
            my_sequence_item txn;

            // Wait until valid is asserted
            @(vif.cb);
            if (!vif.valid) continue;

            // Wait one clock for DUT output to be ready
            @(vif.cb);

            txn = my_sequence_item::type_id::create("txn");

            // Read in/key directly (they are CB outputs, can't be read via cb)
            // Read out via clocking block (it's a CB input)
            txn.plaintext  = vif.in;
            txn.key        = vif.key;
            txn.ciphertext = vif.cb.out;

            `uvm_info(get_type_name(), $sformatf("Monitor captured: PT=%0h KEY=%0h CT=%0h",
                txn.plaintext, txn.key, txn.ciphertext), UVM_HIGH)

            // Broadcast to scoreboard and subscriber
            mon_ap.write(txn);
        end
    endtask

endclass
