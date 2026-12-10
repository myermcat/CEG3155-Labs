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
  signal y2, y1 : std_logic;
  signal Y2n, Y1n : std_logic;

  component dff
    port(
      i_resetBar, i_d, i_enable, i_clock : in std_logic;
      o_q, o_qBar : out std_logic
    );
  end component;

BEGIN

Y2n <= (not(y2) and y1 and i_sp3 and not(i_rxd))
        or (y2 and not(y1))
        or (y2 and y1 and not(i_sp7));

Y1n <= (not(y2) and not(y1) and not(i_rxd))
      or (not(y2) and y1 and not(i_sp3))
      or (y2 and not(y1) and i_sp7 and i_b7)
      or (y2 and y1 and not(i_sp7));

y2_dff: dff
  port map(
    i_resetBar => i_resetBar,
    i_d => Y2n,
    i_enable => '1',
    i_clock => i_clock,
    o_q => y2,
    o_qBar => open
  );

y1_dff: dff
  port map(
    i_resetBar => i_resetBar,
    i_d => Y1n,
    i_enable => '1',
    i_clock => i_clock,
    o_q => y1,
    o_qBar => open
  );

o_idle <= not(y2) and not(y1);
o_start <= not(y2) and y1;
o_data <= y2 and not(y1);
o_stop <= y2 and y1;

END rtl;
