-- the transmitter controller. four states, two flip flops, and they only move
-- on a bit tick, so every state lasts exactly one bit time.
-- idle 00, start 01, data 10, stop 11.

LIBRARY ieee;
USE ieee.std_logic_1164.ALL;

ENTITY transmitterFsm IS
  PORT( -- ports
    i_clock    : IN  STD_LOGIC;
    i_resetBar : IN  STD_LOGIC;
    i_bitTick  : IN  STD_LOGIC;   -- one bit time has gone by
    i_tdrFull  : IN  STD_LOGIC;   -- there is a byte waiting in tdr
    i_c7       : IN  STD_LOGIC;   -- that was the eighth data bit
    o_idle     : OUT STD_LOGIC;
    o_start    : OUT STD_LOGIC;
    o_data     : OUT STD_LOGIC);
END transmitterFsm;

ARCHITECTURE rtl OF transmitterFsm IS

  -- TODO

BEGIN

END rtl;
