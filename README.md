# SPI Master Controller — RTL-to-GDSII Physical Design

A parameterized SPI Master (Mode 0) implemented in Verilog and carried through a complete
RTL-to-GDSII physical design flow using **OpenLane 2 / OpenROAD** on the open-source
**SkyWater 130nm (sky130A)** PDK.

## Overview

- **Protocol:** SPI Mode 0 (CPOL=0, CPHA=0), full-duplex, 8-bit transfers, active-low chip select
- **Target clock:** 100 MHz (10 ns period)
- **Target utilization:** 55–65% (achieved: 77.1% post-routing)
- **Toolchain:** OpenLane 2, OpenROAD, Yosys, Magic, KLayout, netgen
- **PDK:** SkyWater sky130A (sky130_fd_sc_hd standard cell library)

## Repository Structure

```
.
├── src/
│   └── spi_master.v          # RTL source
├── constraints/
│   └── spi_master.sdc        # Timing constraints (SDC)
├── config.json                # OpenLane flow configuration
├── SPI_Master_PD_Report.docx  # Full project report (design, flow, results, signoff)
└── README.md
```

## Results Summary

| Metric | Value |
|---|---|
| Die Area | 4698.52 µm² |
| Core Area | 2686.33 µm² |
| Standard Cell Area | 2070.74 µm² |
| Final Utilization | 77.08% |
| Total Power | 0.850 µW |
| Setup/Hold Violations | 0 (all corners) |
| DRC / LVS / Antenna | Passed |

Full timing, power, and stage-by-stage flow metrics are documented in
[`SPI_Master_PD_Report.docx`](./SPI_Master_PD_Report.docx).

## Running the Flow

```bash
python3 -m openlane --dockerized config.json
```

Requires OpenLane 2 (`pip install openlane`), Docker, and the sky130A PDK
(automatically fetched by OpenLane on first run).

## Design Notes

- FSM-based control (`IDLE → TRANSFER → DONE`) with configurable `DATA_WIDTH` and `CLK_DIVIDER`
- On-chip clock division generates SCLK from the system clock
- MOSI driven on SCLK rising edge, MISO sampled on falling edge (Mode 0 behavior)
- Hand-written SDC constraints (not OpenLane's generic fallback) drive timing closure
