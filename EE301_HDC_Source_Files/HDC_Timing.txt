# This sets a 10ns clock period, correspodning to the 100MHz
# A chosen 100MHz was selected because we referenced the Basys 3 FPGA Board that has a built in 100MHz Oscillator
# This constraint allowed Vivado to check whether our HDC design meets the 100MHz timing requirement
create_clock -name sys_clk -period 10.000 [get_ports clk]