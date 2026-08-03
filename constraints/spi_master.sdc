# SPI Master - Timing Constraints
# Target: 100 MHz system clock (10 ns period)

# Define the primary clock on port 'clk'
create_clock -name clk -period 10.0 [get_ports clk]

# Clock uncertainty - safety margin for jitter/skew
set_clock_uncertainty 0.25 [get_clocks clk]

# Input delay - applies to all inputs except clk itself
set_input_delay -clock clk 2.0 [get_ports {rst start tx_data* miso}]

# Output delay - applies to all outputs
set_output_delay -clock clk 2.0 [get_ports {rx_data* busy sclk mosi cs_n}]
