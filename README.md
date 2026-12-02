# Tetris on FPGA (Nexys A7-100T)

A hardware implementation of Tetris in Verilog HDL targeting the **Digilent Nexys A7-100T** FPGA with **640x480 @ 60 Hz VGA** output, on-screen 4-digit score rendering, start/game-over bitmap screens, and debounced hardware controls.

---

## Features

- **7 Standard Tetrominoes**: Line (`I`), Square (`O`), Inverted-T (`T`), `S`, `Z`, `J`, and `L` pieces with clockwise and anti-clockwise rotation, wall-kick clamping, and settled-block collision detection.
- **10x20 Playfield Grid**: Rendered at 22x22 px per cell with 1 px borders (`[203..433, 11..471]`) over 640x480 VGA.
- **3-State Game FSM**:
  - **Start Screen** (`level1bmp_rom`): Cycle through 3 falling speeds using `down` and press `select` to begin.
  - **Play Screen** (`game_screen`): Live falling piece, LFSR pseudo-random piece generator (`RaNuGe`), row-clearing with score increment, and 4-digit VGA 7-segment score display (`score_conversion` + `segment7`).
  - **Game Over Screen** (`game_over`): Triggered when settled blocks reach row 2 in the spawn columns (`matrix[2][3..6]`); press `select` to return to the start screen.
- **20 ms Input Debouncing & Edge Detection**: Single-cycle pulse generation per button press (`debouncing_circuit` -> `debouncer_delayed` -> `debouncer_delayed_fsm` + `timer_parameter`).

---

## Repository Structure

| File | Description |
| --- | --- |
| `full_game.v` | **Top-level module**. Instantiates VGA controller, debouncers, start/play/game-over screens, and game-state/speed FSMs. |
| `VGA.v` | 640x480 @ 60 Hz VGA timing generator (derives 25 MHz pixel tick from 100 MHz system clock). |
| `game_screen.v` | Play-state controller combining board mapping, block movement/settling, RNG, and 4-digit VGA score overlay. |
| `board_implementation.v` | Maps `(x, y)` VGA pixel coordinates to 10x20 grid indices `(x_b, y_b)` and border flags. |
| `block_logic.v` | Piece coordinate state, spawn positions, gravity drop timer, and CW/CCW rotation & translation deltas. |
| `block_settling.v` | 10x20 occupied-cell matrix, color storage, collision/rotation validation, full-row clearing, score counter, and game-over detection. |
| `collision_detection.v` | Horizontal boundary clamping / wall-kick logic for 10-column playfield (`0..9`). |
| `RaNuGe.v` | 3-bit LFSR pseudo-random block generator (`1..7`). |
| `debouncing_circuit.v` | Rising-edge pulse detector wrapping `debouncer_delayed`. |
| `debouncer_delayed.v` | 20 ms button debouncer combining FSM and parameterized timer. |
| `debouncer_delayed_fsm.v` | 4-state debounce FSM. |
| `timer_parameter.v` | Parameterized clock-cycle counter. |
| `score_conversion.v` | Converts 16-bit binary `score` into thousands, hundreds, tens, and ones BCD digits. |
| `segment7.v` | Maps a 4-bit BCD digit to 13 rectangular sub-segments for VGA score rendering. |
| `level1bmp_rom.v` | Bitmap ROM for the start screen. |
| `game_over.v` | Bitmap ROM for the game-over screen. |
| `Nexys-A7-100T-Master.xdc` | Pin and clock constraints for the Digilent Nexys A7-100T. |

---

## Pin Mapping (Nexys A7-100T)

| Port | Direction | FPGA Pin | Board Signal / Pmod | Description |
| --- | --- | --- | --- | --- |
| `clk` | Input | `E3` | `CLK100MHZ` | 100 MHz system clock |
| `resetn` | Input | `C12` | `CPU_RESETN` | Active-low global reset |
| `select` | Input | `N17` | `BTNC` | Start game / return from Game Over |
| `right` | Input | `C17` | `JA[1]` | Move piece right |
| `down` | Input | `D18` | `JA[2]` | Soft drop (in-game) / speed select (start screen) |
| `left` | Input | `E18` | `JA[3]` | Move piece left |
| `clockwise` | Input | `G17` | `JA[4]` | Rotate piece clockwise |
| `anti_clkwise` | Input | `D17` | `JA[7]` | Rotate piece counter-clockwise |
| `vga[3:0]` | Output | `A3, B4, C5, A4` | `VGA_R[3:0]` | 4-bit Red channel |
| `vga[7:4]` | Output | `C6, A5, B6, A6` | `VGA_G[3:0]` | 4-bit Green channel |
| `vga[11:8]` | Output | `B7, C7, D7, D8` | `VGA_B[3:0]` | 4-bit Blue channel |
| `hsync` | Output | `B11` | `VGA_HS` | VGA horizontal sync |
| `vsync` | Output | `B12` | `VGA_VS` | VGA vertical sync |

> **Note**: Movement and rotation inputs are mapped to Pmod header **JA** (`JA[1..4]`, `JA[7]`) in `Nexys-A7-100T-Master.xdc`. Commented constraints for onboard pushbuttons (`BTNU`, `BTNL`, `BTNR`, `BTND`) are also present in the `.xdc` if you prefer onboard buttons instead of external Pmod inputs.

---

## Building & Programming (Xilinx Vivado)

1. Create a new RTL project in **Vivado** targeting the Nexys A7-100T (`xc7a100tcsg324-1`).
2. Add all `*.v` files as design sources and set `full_game` as the top module.
3. Add `Nexys-A7-100T-Master.xdc` as the constraints file.
4. Run **Synthesis**, **Implementation**, and **Generate Bitstream**.
5. Connect the Nexys A7-100T via USB-JTAG, attach a VGA monitor, and program the device via Vivado Hardware Manager.
