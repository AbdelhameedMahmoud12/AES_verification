class my_driver extends uvm_driver #(my_sequence_item); 

    `uvm_component_utils(my_driver)

    virtual intf vif;

    function new(string name = "my_driver", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual intf)::get(this, "", "vif", vif))
            `uvm_fatal(get_type_name(), "Failed to get virtual interface from config_db!")
    endfunction

    task run_phase(uvm_phase phase);
        // Initialize valid to 0
        vif.valid = 0;

        forever begin
            // Get next transaction from sequencer
            seq_item_port.get_next_item(req);

            // Drive signals via clocking block
            @(vif.cb);
            vif.cb.in    <= req.plaintext;
            vif.cb.key   <= req.key;
            vif.cb.valid <= 1;

            // Wait one clock for combinational DUT to propagate
            @(vif.cb);
            vif.cb.valid <= 0;

            `uvm_info(get_type_name(), $sformatf("Drove: PT=%0h KEY=%0h", req.plaintext, req.key), UVM_MEDIUM)

            // Signal sequencer that item is done
            seq_item_port.item_done();
        end
    endtask

endclass
