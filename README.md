# Single-Stage Pipeline Register (Valid/Ready Handshake)

## Overview

This project implements a fully synthesizable single-stage pipeline register in SystemVerilog using a standard valid/ready handshake protocol.

The module:
- Accepts input data when `in_valid` and `in_ready` are asserted
- Stores one data word internally
- Presents valid output data through `out_valid`
- Correctly handles downstream backpressure
- Prevents data loss or duplication
- Resets to a clean empty state


## Interface

### Input Interface

| Signal | Width | Description |
|----------|----------|----------|
| `in_data` | DATA_WIDTH | Input data |
| `in_valid` | 1 | Indicates input data is valid |
| `in_ready` | 1 | Indicates module can accept data |

---

### Output Interface

| Signal | Width | Description |
|----------|----------|----------|
| `out_data` | DATA_WIDTH | Output data |
| `out_valid` | 1 | Indicates output data is valid |
| `out_ready` | 1 | Indicates downstream is ready |

## Handshake Logic

A transfer occurs only when:

```systemverilog
valid && ready
```

The key flow-control logic used is:

```systemverilog
assign in_ready = !valid_reg || out_ready;
```

This enables:
- Accept data when empty
- Accept new data while current data is simultaneously consumed
- Propagate backpressure correctly
- Maintain maximum throughput

---

## Directory Structure

```text
pipeline-register/
│
├── rtl/
│   └── pipeline_register.sv
│
├── tb/
│   └── tb_pipeline_register.sv
|
├── sim/
│   └── run.sh
│
├── waves/
│   └── waveform.png
│
└── README.md
```

---

## Simulation

### Prerequisites

- Icarus Verilog
- GTKWave

Ubuntu installation:

```bash
sudo apt update
sudo apt install iverilog gtkwave
```

### Run Simulation

```bash
cd sim
chmod +x run.sh
./run.sh
```

### View Waveforms

```bash
gtkwave wave.vcd
```

---

## Verification Scenarios

The testbench verifies:
- Reset behavior
- Basic data transfer
- Backpressure handling
- Upstream stall propagation
- Stall recovery
- Data stability during stalls


---

## Example Waveform

The waveform below demonstrates:

- Successful valid/ready handshakes
- Backpressure propagation
- Stable output data during stalls
- Correct transfer recovery after downstream becomes ready

![Waveform](waves/waveform.png)

---

## Author

Khyati Sisodia

ASIC/RTL Design Intern Assignment Submission
