class my_subscriber extends uvm_subscriber #(my_sequence_item);

    `uvm_component_utils(my_subscriber)

    // Sampled transaction fields for covergroup
    bit [127:0] pt;
    bit [127:0] ky;

    // =====================
    // Functional Covergroup
    // =====================
    covergroup aes_cg;

        // Plaintext upper byte patterns
        pt_upper_byte: coverpoint pt[127:120] {
            bins zeros  = {8'h00};
            bins ones   = {8'hFF};
            bins low    = {[8'h01 : 8'h7F]};
            bins high   = {[8'h80 : 8'hFE]};
        }

        // Plaintext lower byte patterns
        pt_lower_byte: coverpoint pt[7:0] {
            bins zeros  = {8'h00};
            bins ones   = {8'hFF};
            bins low    = {[8'h01 : 8'h7F]};
            bins high   = {[8'h80 : 8'hFE]};
        }

        // Key upper byte patterns
        key_upper_byte: coverpoint ky[127:120] {
            bins zeros  = {8'h00};
            bins ones   = {8'hFF};
            bins low    = {[8'h01 : 8'h7F]};
            bins high   = {[8'h80 : 8'hFE]};
        }

        // Key lower byte patterns
        key_lower_byte: coverpoint ky[7:0] {
            bins zeros  = {8'h00};
            bins ones   = {8'hFF};
            bins low    = {[8'h01 : 8'h7F]};
            bins high   = {[8'h80 : 8'hFE]};
        }

        // All-zero / All-one corner cases
        pt_all_zero: coverpoint (pt == 128'h0) {
            bins hit = {1};
        }

        pt_all_one: coverpoint (pt == {128{1'b1}}) {
            bins hit = {1};
        }

        key_all_zero: coverpoint (ky == 128'h0) {
            bins hit = {1};
        }

        key_all_one: coverpoint (ky == {128{1'b1}}) {
            bins hit = {1};
        }

        // Cross: upper byte of plaintext x upper byte of key
        pt_key_cross: cross pt_upper_byte, key_upper_byte;

    endgroup

    function new(string name = "my_subscriber", uvm_component parent = null);
        super.new(name, parent);
        aes_cg = new();
    endfunction

    function void write(my_sequence_item t);
        pt = t.plaintext;
        ky = t.key;
        aes_cg.sample();
    endfunction

endclass
