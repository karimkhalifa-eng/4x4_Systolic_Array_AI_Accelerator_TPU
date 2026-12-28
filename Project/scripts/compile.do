
#============================================================
# Questa Compilation Script - TPU Project
#============================================================

# Create and map simulation library
if {![file exists work]} {
    vlib work
}
vmap work work

#============================================================
# Compile RTL Modules
#============================================================

vlog -sv rtl/pe.sv
vlog -sv rtl/systolic_array.sv

#============================================================
# Compile Testbenches
#============================================================

vlog -sv tb/pe_tb.sv
# vlog -sv tb/systolic_array_tb.sv

#============================================================
# Start Simulation (optional)
#============================================================

vsim -voptargs=+acc work.pe_tb
# vsim work.systolic_array_tb
add wave -r /*
run -all