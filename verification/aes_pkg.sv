package aes_pkg;

  // AES-128 Parameters
  parameter int N  = 128;       // Key size in bits
  parameter int Nr = 10;        // Number of rounds
  parameter int Nk = 4;         // Number of 32-bit words in key
  parameter int BLOCK_SIZE = 128;

  // Convenience typedefs
  typedef bit [127:0] aes_block_t;
  typedef bit [127:0] aes_key_t;

endpackage
