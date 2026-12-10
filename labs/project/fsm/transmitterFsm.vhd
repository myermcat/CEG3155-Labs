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
  SIGNAL y1, y0   : STD_LOGIC;
  SIGNAL Y1n, Y0n : STD_LOGIC;

  COMPONENT dff IS
    PORT(
      i_resetBar : IN  STD_LOGIC;
      i_d        : IN  STD_LOGIC;
      i_enable   : IN  STD_LOGIC;
      i_clock    : IN  STD_LOGIC;
      o_q        : OUT STD_LOGIC;
      o_qBar     : OUT STD_LOGIC);
  END COMPONENT;

BEGIN

  -- start and data both leave with the high bit set, which is the whole of Y1
  Y1n <= (NOT y1 AND y0) OR (y1 AND NOT y0);

  Y0n <= (NOT y1 AND NOT y0 AND i_tdrFull) OR (y1 AND NOT y0 AND i_c7);

  y1_dff: dff PORT MAP(i_resetBar => i_resetBar, i_d => Y1n,
                       i_enable => i_bitTick, i_clock => i_clock,
                       o_q => y1, o_qBar => open);

  y0_dff: dff PORT MAP(i_resetBar => i_resetBar, i_d => Y0n,
                       i_enable => i_bitTick, i_clock => i_clock,
                       o_q => y0, o_qBar => open);

  -- moore outputs, straight off the flip flops
  o_idle  <= y1 NOR y0;
  o_start <= NOT y1 AND y0;
  o_data  <= y1 AND NOT y0;

END rtl;
