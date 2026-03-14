// =========================================================
// Specialized Sequences for AES Verification Test Scenarios
// =========================================================

// ---------------------------------------------------------
// 1. Random Sequence — 1000+ random (plaintext, key) pairs
// ---------------------------------------------------------
class random_sequence extends uvm_sequence #(my_sequence_item);

    `uvm_object_utils(random_sequence)

    int num_transactions = 1000;

    function new(string name = "random_sequence");
        super.new(name);
    endfunction

    task body();
        `uvm_info(get_type_name(), $sformatf("Starting %0d random transactions", num_transactions), UVM_MEDIUM)
        repeat (num_transactions) begin
            req = my_sequence_item::type_id::create("req");
            start_item(req);
            assert(req.randomize())
                else `uvm_error(get_type_name(), "Randomization failed!")
            finish_item(req);
        end
    endtask

endclass

// ---------------------------------------------------------
// 2. NIST KAT Sequence — FIPS-197 Appendix B Known Answer Test
// ---------------------------------------------------------
class nist_kat_sequence extends uvm_sequence #(my_sequence_item);

    `uvm_object_utils(nist_kat_sequence)

    function new(string name = "nist_kat_sequence");
        super.new(name);
    endfunction

    task body();
        `uvm_info(get_type_name(), "Sending NIST FIPS-197 Appendix B KAT vector", UVM_MEDIUM)
        req = my_sequence_item::type_id::create("req");
        start_item(req);
        req.plaintext = 128'h3243f6a8885a308d313198a2e0370734;
        req.key       = 128'h2b7e151628aed2a6abf7158809cf4f3c;
        finish_item(req);
        // Expected output: 128'h3925841d02dc09fbdc118597196a0b32
    endtask

endclass

// ---------------------------------------------------------
// 3. All-Zeros Sequence — plaintext = 0, key = 0
// ---------------------------------------------------------
class all_zeros_sequence extends uvm_sequence #(my_sequence_item);

    `uvm_object_utils(all_zeros_sequence)

    function new(string name = "all_zeros_sequence");
        super.new(name);
    endfunction

    task body();
        `uvm_info(get_type_name(), "Sending all-zeros vector", UVM_MEDIUM)
        req = my_sequence_item::type_id::create("req");
        start_item(req);
        req.plaintext = 128'h0;
        req.key       = 128'h0;
        finish_item(req);
    endtask

endclass

// ---------------------------------------------------------
// 4. All-Ones Sequence — plaintext = all 1s, key = all 1s
// ---------------------------------------------------------
class all_ones_sequence extends uvm_sequence #(my_sequence_item);

    `uvm_object_utils(all_ones_sequence)

    function new(string name = "all_ones_sequence");
        super.new(name);
    endfunction

    task body();
        `uvm_info(get_type_name(), "Sending all-ones vector", UVM_MEDIUM)
        req = my_sequence_item::type_id::create("req");
        start_item(req);
        req.plaintext = {128{1'b1}};
        req.key       = {128{1'b1}};
        finish_item(req);
    endtask

endclass

// ---------------------------------------------------------
// 5. Key Avalanche Sequence — flip 1 bit in key, check output
// ---------------------------------------------------------
class key_avalanche_sequence extends uvm_sequence #(my_sequence_item);

    `uvm_object_utils(key_avalanche_sequence)

    function new(string name = "key_avalanche_sequence");
        super.new(name);
    endfunction

    task body();
        bit [127:0] base_key = 128'h2b7e151628aed2a6abf7158809cf4f3c;
        bit [127:0] base_pt  = 128'h3243f6a8885a308d313198a2e0370734;

        `uvm_info(get_type_name(), "Starting key avalanche test (128 bit-flips)", UVM_MEDIUM)

        // Send base vector first
        req = my_sequence_item::type_id::create("req");
        start_item(req);
        req.plaintext = base_pt;
        req.key       = base_key;
        finish_item(req);

        // Flip each bit of the key one at a time
        for (int i = 0; i < 128; i++) begin
            req = my_sequence_item::type_id::create("req");
            start_item(req);
            req.plaintext = base_pt;
            req.key       = base_key ^ (128'h1 << i);
            finish_item(req);
        end
    endtask

endclass

// ---------------------------------------------------------
// 6. Plaintext Avalanche Sequence — flip 1 bit in plaintext
// ---------------------------------------------------------
class plaintext_avalanche_sequence extends uvm_sequence #(my_sequence_item);

    `uvm_object_utils(plaintext_avalanche_sequence)

    function new(string name = "plaintext_avalanche_sequence");
        super.new(name);
    endfunction

    task body();
        bit [127:0] base_key = 128'h2b7e151628aed2a6abf7158809cf4f3c;
        bit [127:0] base_pt  = 128'h3243f6a8885a308d313198a2e0370734;

        `uvm_info(get_type_name(), "Starting plaintext avalanche test (128 bit-flips)", UVM_MEDIUM)

        // Send base vector first
        req = my_sequence_item::type_id::create("req");
        start_item(req);
        req.plaintext = base_pt;
        req.key       = base_key;
        finish_item(req);

        // Flip each bit of the plaintext one at a time
        for (int i = 0; i < 128; i++) begin
            req = my_sequence_item::type_id::create("req");
            start_item(req);
            req.plaintext = base_pt ^ (128'h1 << i);
            req.key       = base_key;
            finish_item(req);
        end
    endtask

endclass
class main_sequence extends uvm_sequence #(my_sequence_item);

    `uvm_object_utils(main_sequence)
    random_sequence rs;
    nist_kat_sequence nist_seq;
    all_zeros_sequence azs;
    all_ones_sequence aos;
    key_avalanche_sequence kas;
    plaintext_avalanche_sequence pas;
    function new(string name = "main_sequence");
        super.new(name);
    endfunction

    task body();
        rs = random_sequence::type_id::create("rs");
        rs.start(m_sequencer);
        nist_seq = nist_kat_sequence::type_id::create("nist_seq");
        nist_seq.start(m_sequencer);
        azs = all_zeros_sequence::type_id::create("azs");
        azs.start(m_sequencer);
        aos = all_ones_sequence::type_id::create("aos");
        aos.start(m_sequencer);
        kas = key_avalanche_sequence::type_id::create("kas");
        kas.start(m_sequencer);
        pas = plaintext_avalanche_sequence::type_id::create("pas");
        pas.start(m_sequencer);

    endtask

endclass