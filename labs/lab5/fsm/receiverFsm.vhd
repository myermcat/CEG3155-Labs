-- the receiver controller. four states, two flip flops, and unlike the
-- transmitter it has to watch for the falling edge on any clock, so the flip
-- flops are always enabled and the sample counts come in as conditions.
-- idle 00, start 01, data 10, stop 11.

LIBRARY ieee;
USE ieee.std_logic_1164.ALL;

ENTITY receiverFsm IS
  PORT( -- ports
    i_clock    : IN  STD_LOGIC;
    i_resetBar : IN  STD_LOGIC;
    i_rxd      : IN  STD_LOGIC;
    i_sp3      : IN  STD_LOGIC;   -- a sample tick four samples in, mid bit
    i_sp7      : IN  STD_LOGIC;   -- a sample tick eight samples in, next bit
    i_b7       : IN  STD_LOGIC;   -- that was the eighth data bit
    o_idle     : OUT STD_LOGIC;
    o_start    : OUT STD_LOGIC;
    o_data     : OUT STD_LOGIC;
    o_stop     : OUT STD_LOGIC);
END receiverFsm;

ARCHITECTURE rtl OF receiverFsm IS

  -- TODO

BEGIN

END rtl;
