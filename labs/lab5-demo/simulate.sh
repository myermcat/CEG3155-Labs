#!/bin/sh
# runs the test benches with nvc and leaves a vcd in build/ for each one.
# usage: ./simulate.sh              all ten
#        ./simulate.sh <name>       one of the names below
#
#   baud         the baud rate generator
#   bitcounter   the three bit counter the uart uses three times
#   charcounter  the character counter
#   lookup       every message the character lookup can build
#   senderfsm    the message sender machine on its own
#   message      the whole message sender
#   transmitter  one character onto txd
#   receiver     one character arriving on rxd
#   uart         the uart, txd wired back to rxd
#   chain        a phase change all the way to the line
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
  baud)        run baudGenerator_tb 20us ;;
  bitcounter)  run bitCounter_tb 500ns ;;
  charcounter) run charCounter_tb 500ns ;;
  lookup)      run charLookup_tb 600ns ;;
  senderfsm)   run senderFsm_tb 2us ;;
  message)     run messageSender_tb 5us ;;
  transmitter) run transmitter_tb 700us ;;
  receiver)    run receiver_tb 800us ;;
  uart)        run uart_tb 800us ;;
  chain)       run messageUart_tb 1800us ;;
  all)         run baudGenerator_tb 20us
               run bitCounter_tb 500ns
               run charCounter_tb 500ns
               run charLookup_tb 600ns
               run senderFsm_tb 2us
               run messageSender_tb 5us
               run transmitter_tb 700us
               run receiver_tb 800us
               run uart_tb 800us
               run messageUart_tb 1800us ;;
  *)           echo "usage: $0 [baud|bitcounter|charcounter|lookup|senderfsm|message|transmitter|receiver|uart|chain]" >&2; exit 1 ;;
esac
