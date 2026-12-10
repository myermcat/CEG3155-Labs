# Final project, traffic light controller with a serial port

The lab 3 traffic light runs as before. Every time its state machine moves to a new phase, the
board sends six characters out of the serial port naming the colour on each street.

| Phase | Message |
|---|---|
| main green | `Mg Sr` |
| main yellow | `My Sr` |
| side green | `Mr Sg` |
| side yellow | `Mr Sy` |

Each one ends in a carriage return, so a terminal shows them one to a line.

## The files

| File | What it is |
|---|---|
| `trafficLightController.vhd` | the lab 3 traffic light, with the phase number brought out |
| `fsm/fsmControl.vhd` | the traffic light state machine, four phases |
| `fsm/senderFsm.vhd` | the message sender controller, three states |
| `fsm/dff.vhd` | one bit register, asynchronous reset, synchronous enable |
| `blocks/message/messageSender.vhd` | wires the four message blocks together |
| `blocks/message/charCounter.vhd` | three bit counter, which character is next |
| `blocks/message/charLookup.vhd` | the index and the phase into eight bits of ascii |
| `blocks/change-detect/changeDetect.vhd` | one clock pulse when the phase number moves |
| `blocks/uart/baudGenerator.vhd` | divides 100 mhz by 326, eight samples a bit at 38400 |
| `blocks/counting/` | the lab 3 timers, the lab 4 shift register and counter |
| `blocks/display/bcdDecoder.vhd` | splits a byte into two hexadecimal digits |
| `blocks/provided/` | the clock divider and the seven segment driver from the handouts |
| `test-benches/` | one per block |
| `simulate.sh` | runs the test benches and writes a vcd for each |

## Running the simulations

```sh
./simulate.sh
```

It needs `nvc`. Both waveforms go to `build/` and open in surfer or gtkwave. Either bench runs
on its own with `./simulate.sh baud` or `./simulate.sh message`.

**The message sender bench moves the phase twice.** The write pulses carry `My Sr`, a carriage
return, `Mr Sg`, a carriage return, which is twelve writes.

**The baud bench watches `o_s8`.** The pulse is one clock wide and comes back every 3.26 us,
which is 326 clocks of the 100 mhz oscillator.

## Still to write

| Block | What it does |
|---|---|
| transmitter | takes a byte, adds a start bit and a stop bit, shifts it out on TxD |
| receiver | samples RxD eight times a bit and rebuilds the byte |
| registers | TDR, RDR and the status bits TDRE, RDRF, OE, FE |
| top entity | the traffic light, the sender and the uart on the board pins |
| constraints | the xdc, pins and timing |

The two benches above are what runs today. The board needs the rest first.
