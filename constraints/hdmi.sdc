//Copyright (C)2014-2021 GOWIN Semiconductor Corporation.
//All rights reserved.
//File Title: Timing Constraints file
//GOWIN Version: 1.9.8 
//Created Time: 2021-11-11 12:48:43
# Tang Nano 9K: 27 MHz oscillator -> rPLL 126 MHz -> CLKDIV /5 = 25.2 MHz.
# PLL parameters: (FBDIV_SEL+1)/(IDIV_SEL+1) = 14/3.
create_clock -name clk_osc -period 37.037037 [get_ports {clk}]
create_generated_clock -name clk_5x_pixel -source [get_ports {clk}] -multiply_by 14 -divide_by 3 [get_pins {u_pll/rpll_inst/CLKOUT}]
create_generated_clock -name clk_pixel -source [get_pins {u_pll/rpll_inst/CLKOUT}] -divide_by 5 [get_pins {u_div_5/clkdiv_inst/CLKOUT}]
# The external button asserts reset asynchronously; release is synchronized.
set_false_path -from [get_ports {resetn}]
