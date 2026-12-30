# SYM-1 Simulator V0.1.3

![SYM-1 Simulator](SYM1SIM.png)

Simulator of the Synertek SYM-1, built from the KIM-1 Simulator and the TIM/Jolt Simulator.
Free Pascal and Lazarus, for Windows, Linux and macOS. Tested with Lazarus 3.0 on Linux.

The photos of the board and the keypad are of a SY VIM Model 1 from 1978, the first version of the SYM-1.

## Build

Packages needed, the same as for the other simulators: LazSerialPort, BGRABitmapPack, SynEdit, LCL.
Open `SYM1SIM.lpi` in Lazarus, or: `lazbuild SYM1SIM.lpi`

`SYM1SIM` is defined in the project options, it selects the SYM-1 units in the shared sources.

## Use

- Press Run, then CR on the keypad: `SY1.1` in the display.
- TTY Console on: the SYM-1 is reset and logs on to the console, prompt `.`
- `J0` starts BASIC, `GB000` starts RAE-1. The monitor types the space after a command itself.
- Keys of the PC when the main window has the focus: 0-9 A-F, Enter = CR, - + > <, G = GO, R = REG, M = MEM,
  L = LD 2, T = SAV 2, S = SHIFT, Esc = RST
- PA and PB are the ports of 6522 #1, on the application connector.

### Monitor 1.0 or 1.1

Choose SUPERMON 1.1 or 1.0 in Settings, then use Reset simulation in the menu Simulator. This clears the memory.
The display shows `SY1.1` or `SY1.0`.

SUPERMON 1.0 has a bug, also in the simulator because it is in the ROM: a file in KIM format with a byte $2F cannot be
loaded. At $8D3B the byte is taken for the character `/`, the end of the data. The result is error CC. Tapes in high speed
format are not affected, and in 1.1 it is solved.

### Cassette

The recorder works with the audio signal, so the routines of the monitor ROM do the work: KIM format, high speed,
and any other format. There are no play and record buttons, the SYM-1 controls the motor.
Save, then choose Rewind in the menu Cassette, then load. The tape can be saved to and loaded from a WAV file.

## Memory

| Address | Use |
|---|---|
| 0000 - 7FFF | RAM |
| 8000 - 8FFF | SUPERMON 1.1 or 1.0 |
| 9000 - 9FFF | RAM |
| A000 - A3FF | 6522 #1 |
| A400 - A5FF | 6532 I/O and timer |
| A600 - A7FF | 6532 system RAM, 128 bytes |
| A800 - ABFF | 6522 #2 |
| AC00 - AFFF | 6522 #3 |
| B000 - BFFF, E000 - EFFF | RAE-1, or RAM |
| C000 - DFFF | BASIC V1.1, or RAM |
| F000 - FF7F | RAM |
| FF80 - FFFF | echo of the system RAM |

## Not in this version

- sound of the beeper
- 6522 shift register, handshake and pulse modes, counting pulses on PB6
- 6532 edge detect on PA7 and the interrupt of the 6532 timer (the flag works)
- write protect of user RAM (system RAM is protected)
- the oscilloscope display, the KTM-2 terminal and disk systems

## Test

`test/symtest.lpi` runs 24 checks, parameter 10 or 11 selects the monitor: monitor commands, both cassette formats, WAV files, trace, interrupts, BASIC and RAE.

## ROMs and license

The simulator has the MIT license, see `LICENSE`. That does not cover the ROMs in the `.inc` files:

- BASIC V1.1 is the Synertek version of Microsoft BASIC for the 6502. Microsoft published the source of its 6502 BASIC
  under the MIT license in 2025.
- SUPERMON 1.0 and 1.1 and RAE-1 are copyright Synertek Systems, RAE-1 was written by Carl Moser of Eastern House Software.
