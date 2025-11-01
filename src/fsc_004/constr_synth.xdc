create_clock -period 10.000 -name iclk_1 -waveform {0.000 5.000} [get_ports iclk_1]
create_clock -period 30.003 -name iclk_2 -waveform {0.000 15.002} [get_ports iclk_2]

set_max_delay -datapath_only -from [get_clocks iclk_1] -to [get_clocks iclk_2] 10.0