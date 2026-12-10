-- three bit counter for the uart. it is used three times: once to divide the
-- sample tick down to one tick a bit, once to count the eight data bits going
-- out, and once to find the middle of a bit coming in.
-- the comparisons are here and not in the machines, so a machine sees one bit
-- per question instead of three bits of count.

LIBRARY ieee;
USE ieee.std_logic_1164.ALL;

ENTITY bitCounter IS
  PORT( -- ports
    i_clock    : IN  STD_LOGIC;
    i_resetBar : IN  STD_LOGIC;
    i_clear    : IN  STD_LOGIC;
    i_step     : IN  STD_LOGIC;
    o_count    : OUT STD_LOGIC_VECTOR(2 downto 0);
    o_c3       : OUT STD_LOGIC;   -- four samples, half a bit
    o_c7       : OUT STD_LOGIC);  -- eight samples, a whole bit
END bitCounter;

ARCHITECTURE structural OF bitCounter IS

  COMPONENT dff IS
    PORT(
      i_resetBar : IN  STD_LOGIC;
      i_d        : IN  STD_LOGIC;
      i_enable   : IN  STD_LOGIC;
      i_clock    : IN  STD_LOGIC;
      o_q        : OUT STD_LOGIC;
      o_qBar     : OUT STD_LOGIC);
  END COMPONENT;

  SIGNAL count     : STD_LOGIC_VECTOR(2 downto 0);
  SIGNAL incCount  : STD_LOGIC_VECTOR(2 downto 0);
  SIGNAL nextCount : STD_LOGIC_VECTOR(2 downto 0);
  SIGNAL ffEnable  : STD_LOGIC;

BEGIN
  incCount(0) <= NOT count(0);
  incCount(1) <= count(1) XOR count(0);
  incCount(2) <= count(2) XOR (count(1) AND count(0));

  -- clearing wins over stepping, so a machine can restart the count on the
  -- same edge the tick arrives
  ffEnable <= i_clear OR i_step;

  nextCount(0) <= NOT i_clear AND incCount(0);
  nextCount(1) <= NOT i_clear AND incCount(1);
  nextCount(2) <= NOT i_clear AND incCount(2);

  -- asked while the counter still holds the value, before it steps
  o_c3 <= NOT count(2) AND count(1) AND count(0);
  o_c7 <= count(2) AND count(1) AND count(0);

  FF0: dff PORT MAP(i_resetBar => i_resetBar, i_d => nextCount(0),
                    i_enable => ffEnable, i_clock => i_clock,
                    o_q => count(0), o_qBar => open);
  FF1: dff PORT MAP(i_resetBar => i_resetBar, i_d => nextCount(1),
                    i_enable => ffEnable, i_clock => i_clock,
                    o_q => count(1), o_qBar => open);
  FF2: dff PORT MAP(i_resetBar => i_resetBar, i_d => nextCount(2),
                    i_enable => ffEnable, i_clock => i_clock,
                    o_q => count(2), o_qBar => open);

  o_count <= count;

END structural;
