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
  signal y2, y1 : std_logic;
  signal Y2n, Y1n : std_logic;

  component dff
    port(
      i_resetBar, i_d, i_enable, i_clock : in std_logic;
      o_q, o_qBar : out std_logic
    );
  end component;

BEGIN

  Y2n <= y2 xor y1;
  Y1n <= (not(y2) and not(y1) and i_tdrFull) or (y2 and not(y1) and i_c7);

  y2_dff: dff
  port map(
    i_resetBar => i_resetBar,
    i_d => Y2n,
    i_enable => i_bitTick,
    i_clock => i_clock,
    o_q => y2,
    o_qBar => open
  );

  y1_dff: dff
  port map(
    i_resetBar => i_resetBar,
    i_d => Y1n,
    i_enable => i_bitTick,
    i_clock => i_clock,
    o_q => y1,
    o_qBar => open
  );

  o_idle <= not(y2) and not(y1);
  o_start <= not(y2) and y1;
  o_data <= y2 and not(y1);

END rtl;
