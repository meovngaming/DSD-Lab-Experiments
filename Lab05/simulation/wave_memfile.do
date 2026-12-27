# ModelSim GUI helper script for Lab 5 waveforms (run from LAB5/lab8/sim/out)
# Usage in ModelSim Transcript:
#   cd {c:/Users/Admin/Documents/Homework/DSD_Laboratory/LAB5/lab8/sim/out}
#   do ../wave_memfile.do

vlib work_wave
vmap work work_wave
vlog -work work_wave ../../rtl/mux2.v ../../rtl/adder.v ../../rtl/sl2.v ../../rtl/signext.v \
     ../../rtl/flopenr.v ../../rtl/regfile.v ../../rtl/alu.v ../../rtl/aludec.v \
     ../../rtl/maindec.v ../../rtl/controller.v ../../rtl/datapath.v ../../rtl/mips.v \
     ../../rtl/imem.v ../../rtl/dmem.v ../../rtl/top.v ../../tb/tb_top.v

vsim -lib work_wave -GPROG="memfile" tb_top

add wave -divider "Clock & Reset"
add wave -hex /tb_top/clk /tb_top/reset
add wave -divider "Fetch & Decode"
add wave -hex /tb_top/dut/mips/pc /tb_top/dut/mips/instr
add wave -divider "Controller"
add wave -bin /tb_top/dut/mips/c/regwrite /tb_top/dut/mips/c/regdst /tb_top/dut/mips/c/alusrc \
              /tb_top/dut/mips/c/branch /tb_top/dut/mips/c/memwrite /tb_top/dut/mips/c/memtoreg \
              /tb_top/dut/mips/c/jump /tb_top/dut/mips/c/pcsrc /tb_top/dut/mips/c/zero \
              /tb_top/dut/mips/c/alucontrol
add wave -divider "Datapath & Memory"
add wave -hex /tb_top/dut/mips/dp/srca /tb_top/dut/mips/dp/srcb /tb_top/dut/mips/dp/aluout \
              /tb_top/dut/mips/dp/writedata /tb_top/dut/mips/dp/readdata \
              /tb_top/dut/mips/dp/result /tb_top/dut/mips/dp/writereg

run -all
wave zoom full
