class aes_ref_model;

  // AES S-Box lookup table
  local bit [7:0] sbox[256] = '{
    8'h63, 8'h7c, 8'h77, 8'h7b, 8'hf2, 8'h6b, 8'h6f, 8'hc5, 8'h30, 8'h01, 8'h67, 8'h2b, 8'hfe, 8'hd7, 8'hab, 8'h76,
    8'hca, 8'h82, 8'hc9, 8'h7d, 8'hfa, 8'h59, 8'h47, 8'hf0, 8'had, 8'hd4, 8'ha2, 8'haf, 8'h9c, 8'ha4, 8'h72, 8'hc0,
    8'hb7, 8'hfd, 8'h93, 8'h26, 8'h36, 8'h3f, 8'hf7, 8'hcc, 8'h34, 8'ha5, 8'he5, 8'hf1, 8'h71, 8'hd8, 8'h31, 8'h15,
    8'h04, 8'hc7, 8'h23, 8'hc3, 8'h18, 8'h96, 8'h05, 8'h9a, 8'h07, 8'h12, 8'h80, 8'he2, 8'heb, 8'h27, 8'hb2, 8'h75,
    8'h09, 8'h83, 8'h2c, 8'h1a, 8'h1b, 8'h6e, 8'h5a, 8'ha0, 8'h52, 8'h3b, 8'hd6, 8'hb3, 8'h29, 8'he3, 8'h2f, 8'h84,
    8'h53, 8'hd1, 8'h00, 8'hed, 8'h20, 8'hfc, 8'hb1, 8'h5b, 8'h6a, 8'hcb, 8'hbe, 8'h39, 8'h4a, 8'h4c, 8'h58, 8'hcf,
    8'hd0, 8'hef, 8'haa, 8'hfb, 8'h43, 8'h4d, 8'h33, 8'h85, 8'h45, 8'hf9, 8'h02, 8'h7f, 8'h50, 8'h3c, 8'h9f, 8'ha8,
    8'h51, 8'ha3, 8'h40, 8'h8f, 8'h92, 8'h9d, 8'h38, 8'hf5, 8'hbc, 8'hb6, 8'hda, 8'h21, 8'h10, 8'hff, 8'hf3, 8'hd2,
    8'hcd, 8'h0c, 8'h13, 8'hec, 8'h5f, 8'h97, 8'h44, 8'h17, 8'hc4, 8'ha7, 8'h7e, 8'h3d, 8'h64, 8'h5d, 8'h19, 8'h73,
    8'h60, 8'h81, 8'h4f, 8'hdc, 8'h22, 8'h2a, 8'h90, 8'h88, 8'h46, 8'hee, 8'hb8, 8'h14, 8'hde, 8'h5e, 8'h0b, 8'hdb,
    8'he0, 8'h32, 8'h3a, 8'h0a, 8'h49, 8'h06, 8'h24, 8'h5c, 8'hc2, 8'hd3, 8'hac, 8'h62, 8'h91, 8'h95, 8'he4, 8'h79,
    8'he7, 8'hc8, 8'h37, 8'h6d, 8'h8d, 8'hd5, 8'h4e, 8'ha9, 8'h6c, 8'h56, 8'hf4, 8'hea, 8'h65, 8'h7a, 8'hae, 8'h08,
    8'hba, 8'h78, 8'h25, 8'h2e, 8'h1c, 8'ha6, 8'hb4, 8'hc6, 8'he8, 8'hdd, 8'h74, 8'h1f, 8'h4b, 8'hbd, 8'h8b, 8'h8a,
    8'h70, 8'h3e, 8'hb5, 8'h66, 8'h48, 8'h03, 8'hf6, 8'h0e, 8'h61, 8'h35, 8'h57, 8'hb9, 8'h86, 8'hc1, 8'h1d, 8'h9e,
    8'he1, 8'hf8, 8'h98, 8'h11, 8'h69, 8'hd9, 8'h8e, 8'h94, 8'h9b, 8'h1e, 8'h87, 8'he9, 8'hce, 8'h55, 8'h28, 8'hdf,
    8'h8c, 8'ha1, 8'h89, 8'h0d, 8'hbf, 8'he6, 8'h42, 8'h68, 8'h41, 8'h99, 8'h2d, 8'h0f, 8'hb0, 8'h54, 8'hbb, 8'h16
  };

  // Round Constant (Rcon) lookup table
  local bit [31:0] rcon[10] = '{
    32'h01000000, 32'h02000000, 32'h04000000, 32'h08000000, 32'h10000000,
    32'h20000000, 32'h40000000, 32'h80000000, 32'h1B000000, 32'h36000000
  };

  function new();
  endfunction

  // Galois Field (GF(2^8)) multiplication by 2
  function bit [7:0] gf_mult2(bit [7:0] a);
    if ((a & 8'h80) == 8'h80)
      return (a << 1) ^ 8'h1b;
    else
      return (a << 1);
  endfunction

  // SubBytes: Apply S-Box to each byte
  function bit [127:0] sub_bytes(bit [127:0] state);
    bit [127:0] out_state;
    for (int i = 0; i < 16; i++) begin
      out_state[i*8 +: 8] = sbox[state[i*8 +: 8]];
    end
    return out_state;
  endfunction

  // ShiftRows: Circular shift of rows
  // state is treated as a 4x4 matrix of bytes:
  // [  0,  4,  8, 12 ]
  // [  1,  5,  9, 13 ]
  // [  2,  6, 10, 14 ]
  // [  3,  7, 11, 15 ]
  // Since Verilog represents 128-bit vector [127:0] where state[7:0] is byte 0, but common AES representation
  // puts byte 0 at MSB, we need to map to the specific endianness used in the DUT.
  // Assuming standard implementation matching the provided verilog where:
  // Byte i is bits [(15-i)*8+7 : (15-i)*8]
  function bit [127:0] shift_rows(bit [127:0] state);
    bit [127:0] out;
    bit [7:0] b[16];

    // Map vector to byte array
    for(int i=0; i<16; i++) b[i] = state[127 - 8*i -: 8];

    // Row 0: no shift
    out[127       -: 8] = b[0]; out[127-32    -: 8] = b[4]; out[127-64    -: 8] = b[8]; out[127-96    -: 8] = b[12];
    // Row 1: left shift 1
    out[127-8     -: 8] = b[5]; out[127-40    -: 8] = b[9]; out[127-72    -: 8] = b[13];out[127-104   -: 8] = b[1];
    // Row 2: left shift 2
    out[127-16    -: 8] = b[10];out[127-48    -: 8] = b[14];out[127-80    -: 8] = b[2]; out[127-112   -: 8] = b[6];
    // Row 3: left shift 3
    out[127-24    -: 8] = b[15];out[127-56    -: 8] = b[3]; out[127-88    -: 8] = b[7]; out[127-120   -: 8] = b[11];

    return out;
  endfunction

  // MixColumns: GF(2^8) matrix multiplication on each column
  function bit [127:0] mix_columns(bit [127:0] state);
    bit [127:0] out;
    bit [7:0] b[16];
    bit [7:0] o[16];

    for(int i=0; i<16; i++) b[i] = state[127 - 8*i -: 8];

    for(int c=0; c<4; c++) begin
      int base = c*4;
      o[base+0] = gf_mult2(b[base+0]) ^ gf_mult2(b[base+1]) ^ b[base+1] ^ b[base+2] ^ b[base+3];
      o[base+1] = b[base+0] ^ gf_mult2(b[base+1]) ^ gf_mult2(b[base+2]) ^ b[base+2] ^ b[base+3];
      o[base+2] = b[base+0] ^ b[base+1] ^ gf_mult2(b[base+2]) ^ gf_mult2(b[base+3]) ^ b[base+3];
      o[base+3] = gf_mult2(b[base+0]) ^ b[base+0] ^ b[base+1] ^ b[base+2] ^ gf_mult2(b[base+3]);
    end

    for(int i=0; i<16; i++) out[127 - 8*i -: 8] = o[i];
    return out;
  endfunction

  // Key Expansion: Generate 11 round keys (1408 bits) from 128-bit key
  function bit [1407:0] expand_key(bit [127:0] key);
    bit [1407:0] full_keys;
    bit [31:0] w[44];
    bit [31:0] temp;

    // First 4 words are the key itself
    for(int i=0; i<4; i++) w[i] = key[127 - 32*i -: 32];

    for (int i = 4; i < 44; i++) begin
      temp = w[i-1];
      if (i % 4 == 0) begin
        // RotWord + SubWord + Rcon
        bit [31:0] rot = {temp[23:0], temp[31:24]};
        temp = {sbox[rot[31:24]], sbox[rot[23:16]], sbox[rot[15:8]], sbox[rot[7:0]]} ^ rcon[i/4 - 1];
      end
      w[i] = w[i-4] ^ temp;
    end

    // Pack back into 1408 bits.
    // fullkeys[1407-:128] is Round Key 0
    // fullkeys[127:0] is Round Key 10
    // But we need to check how the DUT uses it.
    for (int r = 0; r <= 10; r++) begin
       full_keys[1407 - 128*r -: 128] = {w[r*4], w[r*4+1], w[r*4+2], w[r*4+3]};
    end

    return full_keys;
  endfunction

  // Main AES Encryption function
  function bit [127:0] encrypt(bit [127:0] plaintext, bit [127:0] key);
    bit [127:0] state;
    bit [1407:0] full_keys;
    bit [127:0] round_key;

    full_keys = expand_key(key);

    // Initial AddRoundKey
    round_key = full_keys[1407 -: 128];
    state = plaintext ^ round_key;

    // 9 Full Rounds
    for (int r = 1; r < 10; r++) begin
      state = sub_bytes(state);
      state = shift_rows(state);
      state = mix_columns(state);
      round_key = full_keys[1407 - 128*r -: 128];
      state = state ^ round_key;
    end

    // Final Round (No MixColumns)
    state = sub_bytes(state);
    state = shift_rows(state);
    round_key = full_keys[1407 - 128*10 -: 128];
    state = state ^ round_key;

    return state;
  endfunction

endclass
