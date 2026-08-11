# Verilog Waveform Generator

A synthesizable **digital waveform generator** designed using Verilog HDL.

The project uses a **phase accumulator / Numerically Controlled Oscillator (NCO)** architecture to generate multiple digital waveforms. The output waveform can be selected between **Square, Sawtooth, Triangle, and Sine** waves.

The design is verified using a Verilog testbench and can be analyzed using GTKWave.

---

## Features

* Verilog HDL implementation
* 8-bit digital waveform output
* Phase accumulator based design
* Numerically Controlled Oscillator (NCO)
* Programmable frequency control
* Four waveform types:

  * Square
  * Sawtooth
  * Triangle
  * Sine
* 16-bit phase accumulator
* 16-entry sine lookup table
* Enable control
* Reset control
* Synthesizable RTL
* Icarus Verilog simulation
* GTKWave waveform analysis

---

## Waveform Selection

The `wave_select` input determines the generated waveform.

| `wave_select` | Waveform |
| ------------- | -------- |
| `2'b00`       | Square   |
| `2'b01`       | Sawtooth |
| `2'b10`       | Triangle |
| `2'b11`       | Sine     |

---

## System Configuration

| Parameter         |      Value |
| ----------------- | ---------: |
| System Clock      |     50 MHz |
| Phase Accumulator |    16 bits |
| Output Resolution |     8 bits |
| Sine LUT          | 16 samples |
| Output Range      |      0–255 |
| Design Type       |        NCO |

---

## Project Structure

```text
verilog-waveform-generator/
│
├── rtl/
│   └── waveform_generator.v
│
├── tb/
│   └── waveform_generator_tb.v
│
├── simulation/
│   └── waveform_generator.vcd
│
└── README.md
```

---

## Block Diagram

```text
                    phase_inc
                       │
                       ▼
                ┌──────────────┐
                │    Adder     │
                └──────┬───────┘
                       │
                       ▼
                ┌──────────────┐
                │    Phase     │
                │ Accumulator  │
                └──────┬───────┘
                       │
                       ▼
                ┌──────────────┐
                │    Waveform  │
                │   Selection  │
                └──────┬───────┘
                       │
          ┌────────────┼────────────┐
          │            │            │
          ▼            ▼            ▼
       Square       Sawtooth     Triangle
          │            │            │
          └────────────┼────────────┘
                       │
                       ▼
                 Sine LUT
                       │
                       ▼
               waveform_out[7:0]
```

---

## Inputs and Outputs

### Inputs

| Signal        | Width | Description                |
| ------------- | ----: | -------------------------- |
| `clk`         |     1 | System clock               |
| `rst`         |     1 | Active-high reset          |
| `enable`      |     1 | Enables phase accumulation |
| `phase_inc`   |    16 | Frequency control word     |
| `wave_select` |     2 | Selects waveform           |

### Output

| Signal         | Width | Description                |
| -------------- | ----: | -------------------------- |
| `waveform_out` |     8 | Generated digital waveform |

---

## How It Works

The waveform generator is based on a **phase accumulator**.

On every rising edge of the clock:

```text
phase_acc = phase_acc + phase_inc
```

The phase accumulator continuously wraps around when it reaches its maximum value.

The upper bits of the phase accumulator are then used to generate the selected waveform.

---

## Frequency Control

The output frequency is approximately:

```text
Fout = (phase_inc × Fclk) / 2^N
```

where:

* `Fout` = Output waveform frequency
* `Fclk` = System clock frequency
* `phase_inc` = Frequency control word
* `N` = Phase accumulator width

For this design:

```text
Fclk = 50 MHz
N = 16
```

### Example

If:

```text
phase_inc = 655
```

then:

```text
Fout = (655 × 50,000,000) / 65,536

Fout ≈ 500 kHz
```

Therefore, changing `phase_inc` changes the output frequency without changing the system clock.

---

## Waveform Generation

### 1. Square Wave

The most significant phase bit is used to generate the square wave.

```text
       ┌───────┐       ┌───────┐
       │       │       │       │
───────┘       └───────┘       └──────
```

Output levels:

```text
0x00 → 0xFF → 0x00 → 0xFF
```

---

### 2. Sawtooth Wave

The upper 8 bits of the phase accumulator are used directly.

```text
        /|        /|
       / |       / |
      /  |      /  |
     /   |     /   |
────/    |────/    |────
```

Output gradually increases from:

```text
0 → 255
```

and then wraps back to zero.

---

### 3. Triangle Wave

The phase is mirrored during the second half of the cycle.

```text
        /\
       /  \
      /    \
     /      \
────/        \────
```

The output increases and then decreases.

---

### 4. Sine Wave

A lookup table is used to generate the sine waveform.

The design contains 16 digital samples:

```text
128
177
218
245
255
245
218
177
128
79
38
11
0
11
38
79
```

These values approximate one complete sine cycle.

---

## Simulation

### Required Tools

* Icarus Verilog
* GTKWave

### Compile

```bash
iverilog -o waveform_sim rtl/waveform_generator.v tb/waveform_generator_tb.v
```

### Run Simulation

```bash
vvp waveform_sim
```

### View Waveform

```bash
gtkwave waveform_generator.vcd
```

---

## Expected Simulation Output

```text
----------------------------------------
          SQUARE WAVE TEST
----------------------------------------

TIME=110 ns | WAVE=0 | PHASE=1000 | OUTPUT=0
TIME=130 ns | WAVE=0 | PHASE=2000 | OUTPUT=0
TIME=150 ns | WAVE=0 | PHASE=3000 | OUTPUT=0
...
TIME=250 ns | WAVE=0 | PHASE=8000 | OUTPUT=255

----------------------------------------
         SAWTOOTH WAVE TEST
----------------------------------------

TIME=1110 ns | WAVE=1 | OUTPUT=16
TIME=1130 ns | WAVE=1 | OUTPUT=32
TIME=1150 ns | WAVE=1 | OUTPUT=48
TIME=1170 ns | WAVE=1 | OUTPUT=64
...

----------------------------------------
          TRIANGLE WAVE TEST
----------------------------------------

TIME=2110 ns | WAVE=2 | OUTPUT=16
TIME=2130 ns | WAVE=2 | OUTPUT=32
TIME=2150 ns | WAVE=2 | OUTPUT=48
...
TIME=2270 ns | WAVE=2 | OUTPUT=239

----------------------------------------
            SINE WAVE TEST
----------------------------------------

TIME=3110 ns | WAVE=3 | OUTPUT=128
TIME=3130 ns | WAVE=3 | OUTPUT=177
TIME=3150 ns | WAVE=3 | OUTPUT=218
TIME=3170 ns | WAVE=3 | OUTPUT=245
TIME=3190 ns | WAVE=3 | OUTPUT=255
...

----------------------------------------
       SIMULATION COMPLETE
----------------------------------------
```

> The exact simulation values depend on the sampling point relative to the phase accumulator update.

---

## Expected Waveforms

The GTKWave output should show four different digital waveforms:

```text
Square:

████████        ████████
        ████████


Sawtooth:

      /|      /|
     / |     / |
    /  |    /  |
___/   |___/   |___


Triangle:

      /\
     /  \
    /    \
   /      \
__/        \__


Sine:

       ~~~
     ~~   ~~
   ~~       ~~
 ~~           ~~
```

---

## Applications

This waveform generator architecture can be used in:

* Function generators
* FPGA-based signal generation
* Digital synthesizers
* DDS systems
* Communication systems
* Digital modulation
* DSP experiments
* Audio signal generation
* Test and measurement systems
* FPGA laboratory projects

---

## Future Improvements

Possible improvements include:

* Increase sine LUT resolution
* 12-bit or 16-bit waveform output
* 32-bit phase accumulator
* Configurable amplitude
* DC offset control
* PWM output
* External DAC interface
* SPI DAC interface
* AXI4-Lite control interface
* Frequency sweep
* Frequency modulation
* Amplitude modulation
* Phase modulation
* FPGA board implementation
* Real-time waveform selection

---

## Learning Outcomes

This project demonstrates practical knowledge of:

* Verilog HDL
* RTL design
* Digital signal generation
* Phase accumulators
* Numerically Controlled Oscillators
* Lookup tables
* Counters and registers
* Frequency control
* Digital waveform synthesis
* Testbench development
* Simulation
* GTKWave waveform analysis
* FPGA-oriented design

---

## Tools Used

| Tool           | Purpose           |
| -------------- | ----------------- |
| Verilog HDL    | RTL Design        |
| Icarus Verilog | Simulation        |
| GTKWave        | Waveform Analysis |
| Git            | Version Control   |
| GitHub         | Project Hosting   |