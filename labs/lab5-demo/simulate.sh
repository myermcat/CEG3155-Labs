#!/bin/sh
# runs the test benches with nvc and leaves a vcd in build/ for each one.
# usage: ./simulate.sh           all four
#        ./simulate.sh baud      the baud rate generator
#        ./simulate.sh message   the message sender
#        ./simulate.sh uart      the uart, txd wired back to rxd
#        ./simulate.sh chain     a phase change all the way to the line
set -e
cd "$(dirname "$0")"
mkdir -p build
W="--work=build/work"

SOURCES="fsm/dff.vhd
blocks/counting/bitCounter.vhd
blocks/counting/shiftRegister.vhd
blocks/change-detect/changeDetect.vhd
blocks/uart/byteRegister.vhd
blocks/uart/txShiftRegister.vhd
blocks/uart/baudGenerator.vhd
fsm/transmitterFsm.vhd
fsm/receiverFsm.vhd
blocks/uart/transmitter.vhd
blocks/uart/receiver.vhd
blocks/uart/uart.vhd
fsm/senderFsm.vhd
blocks/message/charCounter.vhd
blocks/message/charLookup.vhd
blocks/message/messageSender.vhd"

nvc $W -a $SOURCES

run() {
  nvc $W -a "test-benches/$1/$1.vhd"
  nvc $W -e "$1"
  nvc $W -r "$1" --wave="build/$1.vcd" --format=vcd --stop-time="$2"
  echo "wrote build/$1.vcd"
}

case "${1:-all}" in
  baud)    run baudGenerator_tb 20us ;;
  message) run messageSender_tb 5us ;;
  uart)    run uart_tb 800us ;;
  chain)   run messageUart_tb 1800us ;;
  all)     run baudGenerator_tb 20us
           run messageSender_tb 5us
           run uart_tb 800us
           run messageUart_tb 1800us ;;
  *)       echo "usage: $0 [baud|message|uart|chain]" >&2; exit 1 ;;
esac
