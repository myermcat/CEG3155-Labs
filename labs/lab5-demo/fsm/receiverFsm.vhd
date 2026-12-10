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
  SIGNAL y1, y0   : STD_LOGIC;
  SIGNAL Y1n, Y0n : STD_LOGIC;
  SIGNAL idl, srt, dat, stp : STD_LOGIC;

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

  idl <= y1 NOR y0;
  srt <= NOT y1 AND y0;
  dat <= y1 AND NOT y0;
  stp <= y1 AND y0;

  -- the line is still low half a bit after the edge, so it was a real start
  -- bit and not a glitch
  Y1n <= (srt AND i_sp3 AND NOT i_rxd) OR dat OR (stp AND NOT i_sp7);

  Y0n <= (idl AND NOT i_rxd) OR (srt AND NOT i_sp3)
      OR (dat AND i_sp7 AND i_b7) OR (stp AND NOT i_sp7);

  y1_dff: dff PORT MAP(i_resetBar => i_resetBar, i_d => Y1n,
                       i_enable => '1', i_clock => i_clock,
                       o_q => y1, o_qBar => open);

  y0_dff: dff PORT MAP(i_resetBar => i_resetBar, i_d => Y0n,
                       i_enable => '1', i_clock => i_clock,
                       o_q => y0, o_qBar => open);

  o_idle  <= idl;
  o_start <= srt;
  o_data  <= dat;
  o_stop  <= stp;

END rtl;
