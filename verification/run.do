vlib work

vlog +acc \
  ../design/addRoundKey.v \
  ../design/subBytes.v \
  ../design/sbox.v \
  ../design/shiftRows.v \
  ../design/mixColumns.v \
  ../design/keyExpansion.v \
  ../design/encryptRound.v \
  ../design/AES_Encrypt.v \
  aes_pkg.sv \
  intf.sv \
  pack_1.sv \
  top.sv

vsim -c top -voptargs=+acc -coverage +UVM_TESTNAME=my_test -do "run -all; coverage save my_test.ucdb; quit -sim"
vcover report -details my_test.ucdb -output coverage_report.txt
