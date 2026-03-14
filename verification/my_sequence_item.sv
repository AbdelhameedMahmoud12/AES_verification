class my_sequence_item extends uvm_sequence_item;

    `uvm_object_utils(my_sequence_item)

    // Transaction fields
    rand bit [127:0] plaintext;   // DUT input
    rand bit [127:0] key;         // Encryption key
    bit [127:0] ciphertext;       // DUT output (not randomized)


    // Constructor
    function new(string name = "my_sequence_item");
        super.new(name);
    endfunction

endclass
