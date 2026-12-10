-- the three bit counter the uart uses three times. c3 is four samples and c7
-- is eight, and both have to fire one count early.

LIBRARY ieee;
USE ieee.std_logic_1164.ALL;

ENTITY bitCounter_tb IS
END bitCounter_tb;

ARCHITECTURE sim OF bitCounter_tb IS

  COMPONENT bitCounter IS
    PORT(
      i_clock, i_resetBar, i_clear, i_step : IN STD_LOGIC;
      o_count : OUT STD_LOGIC_VECTOR(2 downto 0);
      o_c3, o_c7 : OUT STD_LOGIC);
  END COMPONENT;

  SIGNAL clock    : STD_LOGIC := '0';
  SIGNAL resetBar : STD_LOGIC := '0';
  SIGNAL clear    : STD_LOGIC := '0';
  SIGNAL step     : STD_LOGIC := '0';
  SIGNAL count    : STD_LOGIC_VECTOR(2 downto 0);
  SIGNAL c3, c7   : STD_LOGIC;

BEGIN

  uut : bitCounter PORT MAP(
    i_clock => clock, i_resetBar => resetBar,
    i_clear => clear, i_step => step,
    o_count => count, o_c3 => c3, o_c7 => c7);

  clock <= NOT clock AFTER 5 ns;
  resetBar <= '0', '1' AFTER 12 ns;

  stim : PROCESS
  BEGIN
    WAIT FOR 50 ns;

    -- twelve steps, so it passes both comparisons and wraps
    FOR i IN 0 TO 11 LOOP
      WAIT UNTIL clock = '1';
      step <= '1';
      WAIT UNTIL clock = '1';
      step <= '0';
    END LOOP;

    WAIT UNTIL clock = '1';
    clear <= '1';
    WAIT UNTIL clock = '1';
    WAIT UNTIL clock = '1';
    clear <= '0';

    WAIT FOR 100 ns;
    WAIT;
  END PROCESS;

END sim;
