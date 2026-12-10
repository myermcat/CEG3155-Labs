-- runs the generator for a while and watches the sample tick. the pulse should
-- be one clock wide and come back every 326 clocks, which is 3.26 us.

LIBRARY ieee;
USE ieee.std_logic_1164.ALL;

ENTITY baudGenerator_tb IS
END baudGenerator_tb;

ARCHITECTURE sim OF baudGenerator_tb IS

  COMPONENT baudGenerator IS
    PORT(
      i_clock    : IN  STD_LOGIC;
      i_resetBar : IN  STD_LOGIC;
      o_s8       : OUT STD_LOGIC);
  END COMPONENT;

  SIGNAL clock    : STD_LOGIC := '0';
  SIGNAL resetBar : STD_LOGIC := '0';
  SIGNAL s8       : STD_LOGIC;

BEGIN

  uut: baudGenerator PORT MAP(
    i_clock    => clock,
    i_resetBar => resetBar,
    o_s8       => s8
  );

  -- 100 mhz
  clock <= NOT clock AFTER 5 ns;

  resetBar <= '0', '1' AFTER 12 ns;

END sim;
