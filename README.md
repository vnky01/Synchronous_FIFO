# Synchronous FIFO

A parameterized, synthesizable **Synchronous FIFO (First-In, First-Out)** memory buffer written in Verilog/SystemVerilog. This design operates within a single clock domain and supports configurable data width and buffer depth.

---

## Features

* **Single Clock Domain:** Shared clock (`clk`) for both read and write operations.
* **Parameterized Design:** Easily configurable `DATA_WIDTH` and `DEPTH` via parameters.
* **Status Flags:** Real-time `full` and `empty` flags to prevent overflow and underflow.
* **Simultaneous Read/Write:** Supports concurrent read and write operations in the same clock cycle (when not full or empty).
* **Synthesizable RTL:** Clean, standard HDL coding style suitable for both FPGA and ASIC synthesis.

---

## Block Diagram

```text
                 +---------------------------+
   wr_en ------->|                           |-----> full
 data_in ------->|     Synchronous FIFO      |
                 |  (DEPTH x DATA_WIDTH)     |-----> empty
   rd_en ------->|                           |
     clk ------->|                           |-----> data_out
   rst_n ------->|                           |
                 +---------------------------+
```

---

## Parameters

| Parameter | Default | Description |
| :--- | :--- | :--- |
| `DATA_WIDTH` | `8` | Bit-width of each data word stored in the FIFO. |
| `DEPTH` | `16` | Total number of entries the FIFO can hold (typically a power of 2). |
| `ADDR_WIDTH` | `$clog2(DEPTH)` | Derived width of the read/write address pointers. |

---

## Interface / Port Description

| Signal Name | Direction | Width | Description |
| :--- | :--- | :--- | :--- |
| `clk` | Input | 1 | System clock signal (rising-edge triggered). |
| `rst_n` | Input | 1 | Active-low reset signal. |
| `wr_en` | Input | 1 | Write enable. Writes `data_in` when high and `!full`. |
| `data_in` | Input | `DATA_WIDTH` | Input data bus to be written into the FIFO. |
| `rd_en` | Input | 1 | Read enable. Outputs data to `data_out` when high and `!empty`. |
| `data_out` | Output | `DATA_WIDTH` | Output data bus read from the FIFO. |
| `full` | Output | 1 | High when the FIFO cannot accept any more data. |
| `empty` | Output | 1 | High when the FIFO has no valid data to read. |

---

## Architecture & Logic

1. **Memory Array:** Implemented as a 2D register array (`reg [DATA_WIDTH-1:0] mem [0:DEPTH-1]`).
2. **Pointers:** Uses separate write (`wr_ptr`) and read (`rd_ptr`) pointers of width `ADDR_WIDTH + 1`.
   * The lower `ADDR_WIDTH` bits index the memory array.
   * The extra MSB (wrap-around bit) is used to distinguish between **full** and **empty** states when the lower bits are equal.
3. **Flag Generation:**
   * **Empty:** `wr_ptr == rd_ptr`
   * **Full:** `(wr_ptr[ADDR_WIDTH] != rd_ptr[ADDR_WIDTH]) && (wr_ptr[ADDR_WIDTH-1:0] == rd_ptr[ADDR_WIDTH-1:0])`

---

## Directory Structure

```text
synchronous-fifo/
├── rtl/
│   └── sync_fifo.v       # Parameterized Synchronous FIFO RTL module
├── tb/
│   └── sync_fifo_tb.v    # Self-checking testbench
└── README.md             # Project documentation
```

---

## Getting Started & Simulation

You can simulate this design using standard open-source or commercial HDL simulators.

### Using Icarus Verilog (`iverilog`)

```bash
# 1. Compile the RTL and Testbench
iverilog -o sync_fifo_sim rtl/sync_fifo.v tb/sync_fifo_tb.v

# 2. Run the simulation
vvp sync_fifo_sim

# 3. View waveforms (if VCD dump is enabled in testbench)
gtkwave dump.vcd
```

### Using Verilator

```bash
# Lint the RTL for synthesis and style warnings
verilator --lint-only -Wall rtl/sync_fifo.v
```

---

## Verification Scenarios

The included testbench verifies the following corner cases:
* Reset behavior (`full == 0`, `empty == 1`, pointers cleared).
* Writing until `full` flag asserts and verifying overflow protection.
* Reading until `empty` flag asserts and verifying underflow protection.
* Simultaneous read and write operations at steady state.
* Pointer wrap-around behavior across multiple fill/drain cycles.

---
## Simulation results
<img width="1666" height="403" alt="image" src="https://github.com/user-attachments/assets/54fd0d79-93b9-479c-bfbf-bb46858a42c8" />


## License

This project is open-source and available under the [MIT License](LICENSE).
