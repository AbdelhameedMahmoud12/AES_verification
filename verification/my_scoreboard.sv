class my_scoreboard extends uvm_scoreboard;

    `uvm_component_utils(my_scoreboard)

    // Analysis export to receive transactions from monitor
    uvm_analysis_imp #(my_sequence_item, my_scoreboard) item_collected_export;

    // Reference model instance
    aes_ref_model ref_model;

    // Statistics
    int num_passed;
    int num_failed;

    function new(string name = "my_scoreboard", uvm_component parent = null);
        super.new(name, parent);
        num_passed = 0;
        num_failed = 0;
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        item_collected_export = new("item_collected_export", this);
        ref_model = new();
    endfunction

    // write function called by monitor via analysis port
    function void write(my_sequence_item txn);
        bit [127:0] expected_ct;

        // 1. Calculate Expected Output using Reference Model
        expected_ct = ref_model.encrypt(txn.plaintext, txn.key);

        // 2. Compare Actual (txn.ciphertext) vs Expected
        if (txn.ciphertext === expected_ct) begin
            num_passed++;
            `uvm_info(get_type_name(), $sformatf("PASS: PT=%0h KEY=%0h\n  EXPECTED CT=%0h\n  ACTUAL   CT=%0h",
                txn.plaintext, txn.key, expected_ct, txn.ciphertext), UVM_HIGH)
        end else begin
            num_failed++;
            `uvm_error(get_type_name(), $sformatf("FAIL: PT=%0h KEY=%0h\n  EXPECTED CT=%0h\n  ACTUAL   CT=%0h",
                txn.plaintext, txn.key, expected_ct, txn.ciphertext))
        end
    endfunction

    function void report_phase(uvm_phase phase);
        super.report_phase(phase);
        `uvm_info(get_type_name(), "---------------------------------------", UVM_NONE)
        `uvm_info(get_type_name(), $sformatf("SCOREBOARD RESULTS: PASSED=%0d, FAILED=%0d", num_passed, num_failed), UVM_NONE)
        `uvm_info(get_type_name(), "---------------------------------------", UVM_NONE)
    endfunction

endclass
