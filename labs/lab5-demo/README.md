# Final project, traffic light controller with a serial port

**The lab 3 traffic light runs as before.** Every time its state machine moves to a new phase,
the board sends six characters out of the serial port naming the colour on each street. A
character typed back at the terminal flips the two streets round.

| Phase | Message |
|---|---|
| main green | `Mg Sr` |
| main yellow | `My Sr` |
| side green | `Mr Sg` |
| side yellow | `Mr Sy` |

Each one ends in a carriage return, so a terminal shows them one to a line.

## On the board

`trafficLightUart.vhd` is the top entity and `trafficLightUart.xdc` is the pin file. The one
micro usb cable carries the programming and the serial link together, because the Nexys A7 has
its own ft2232h bridge and needs no level shifter.

Open a terminal on the board's serial port at **38400 baud, 8N1, no flow control**. The switches
set the two programmable periods, SW0 to SW3 the main green and SW4 to SW7 the side yellow, and
BTNC is the car sensor.

## The files

| File | What it is |
|---|---|
| `trafficLightUart.vhd` | the top entity, ports are the board pins of table 4 |
| `trafficLightUart.xdc` | pin and timing constraints |
| `trafficLightController.vhd` | the lab 3 traffic light, with the phase number brought out |
| `fsm/fsmControl.vhd` | the traffic light state machine, four phases |
| `fsm/senderFsm.vhd` | the message sender controller, three states |
| `fsm/transmitterFsm.vhd` | the transmitter controller, four states, one bit time each |
| `fsm/receiverFsm.vhd` | the receiver controller, four states |
| `fsm/dff.vhd` | one bit register, asynchronous reset, synchronous enable |
| `blocks/uart/uart.vhd` | one baud generator, the transmitter and the receiver |
| `blocks/uart/baudGenerator.vhd` | divides 100 mhz by 326, eight samples a bit at 38400 |
| `blocks/uart/transmitter.vhd` | tdr, the shift register, and the tdre flag |
| `blocks/uart/receiver.vhd` | rsr, rdr, and the rdrf, fe and oe flags |
| `blocks/uart/byteRegister.vhd` | eight bits with an enable, used for tdr and rdr |
| `blocks/uart/txShiftRegister.vhd` | parallel load then shift right, least significant bit first |
| `blocks/message/messageSender.vhd` | wires the four message blocks together |
| `blocks/message/charCounter.vhd` | three bit counter, which character is next |
| `blocks/message/charLookup.vhd` | the index and the phase into eight bits of ascii |
| `blocks/change-detect/changeDetect.vhd` | one clock pulse when the phase number moves |
| `blocks/counting/bitCounter.vhd` | three bit counter, used three times in the uart |
| `blocks/counting/shiftRegister.vhd` | eight bit shift register, serial in, used as rsr |
| `blocks/counting/` | the rest is the lab 3 timers |
| `blocks/display/bcdDecoder.vhd` | splits a byte into two hexadecimal digits |
| `blocks/provided/` | the clock divider and the seven segment driver from the handouts |
| `test-benches/` | ten of them |
| `simulate.sh` | runs them and writes a vcd for each |

## Running the simulations

```sh
./simulate.sh
```

It needs `nvc`. The waveforms go to `build/` and open in surfer or gtkwave. One at a time by
name, as in `./simulate.sh receiver`.

| Name | Bench | What it shows |
|---|---|---|
| `baud` | `baudGenerator_tb` | the sample tick, one clock wide, every 3.26 us |
| `bitcounter` | `bitCounter_tb` | c3 while the count reads 3 and c7 while it reads 7 |
| `charcounter` | `charCounter_tb` | c5 while the count reads 5, and the clear back to zero |
| `lookup` | `charLookup_tb` | all 48 combinations, the four messages and the four reversed |
| `senderfsm` | `senderFsm_tb` | idle, wait, write and back, six write pulses then idle |
| `message` | `messageSender_tb` | twelve writes over two phase changes, `My Sr` then `Mr Sg` |
| `transmitter` | `transmitter_tb` | M on txd, then y written while M is still on the line |
| `receiver` | `receiver_tb` | a 2 us dip thrown away, then M and y into rdr, fe and oe low |
| `uart` | `uart_tb` | txd wired back to rxd, M and y out and M and y back |
| `chain` | `messageUart_tb` | one phase change and six frames spelling `My Sr` and a return |

The chain bench is the one to show. Every frame on the line starts low and ends high and the
eight bits between them read least significant first, which is what a terminal expects.
