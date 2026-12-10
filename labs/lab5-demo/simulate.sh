#!/bin/sh
# runs the test benches with nvc and leaves a vcd in build/ for each one.
# usage: ./simulate.sh           both
#        ./simulate.sh baud      the baud rate generator only
#        ./simulate.sh message   the message sender only
set -e
cd "$(dirname "$0")"
mkdir -p build

baud() {
  nvc --work=build/work -a fsm/dff.vhd blocks/uart/baudGenerator.vhd \
      test-benches/baudGenerator_tb/baudGenerator_tb.vhd
  nvc --work=build/work -e baudGenerator_tb
  nvc --work=build/work -r baudGenerator_tb \
      --wave=build/baudGenerator_tb.vcd --format=vcd --stop-time=20us
  echo "wrote build/baudGenerator_tb.vcd"
}

message() {
  nvc --work=build/work -a fsm/dff.vhd blocks/change-detect/changeDetect.vhd \
      fsm/senderFsm.vhd blocks/message/charCounter.vhd \
      blocks/message/charLookup.vhd blocks/message/messageSender.vhd \
      test-benches/messageSender_tb/messageSender_tb.vhd
  nvc --work=build/work -e messageSender_tb
  nvc --work=build/work -r messageSender_tb \
      --wave=build/messageSender_tb.vcd --format=vcd --stop-time=5us
  echo "wrote build/messageSender_tb.vcd"
}

case "${1:-all}" in
  baud)    baud ;;
  message) message ;;
  all)     baud; message ;;
  *)       echo "usage: $0 [baud|message]" >&2; exit 1 ;;
esac
