-- counts which of the six characters is going out. clear holds it at zero
-- while we are idle, step moves it on once per character written.

LIBRARY ieee;
USE ieee.std_logic_1164.ALL;

ENTITY charCounter IS
  PORT( -- ports
    i_clock    : IN  STD_LOGIC;
    i_resetBar : IN  STD_LOGIC;
    i_clear    : IN  STD_LOGIC;
    i_step     : IN  STD_LOGIC;
    o_index    : OUT STD_LOGIC_VECTOR(2 downto 0);
    o_c5       : OUT STD_LOGIC);
END charCounter;

ARCHITECTURE structural OF charCounter IS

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

  -- enable when stepping or when being cleared
  ffEnable <= i_clear OR i_step;

  nextCount(0) <= NOT i_clear AND incCount(0);

  nextCount(1) <= NOT i_clear AND incCount(1);

  nextCount(2) <= NOT i_clear AND incCount(2);

  FF0: dff PORT MAP(
    i_resetBar => i_resetBar,
    i_d        => nextCount(0),
    i_enable   => ffEnable,
    i_clock    => i_clock,
    o_q        => count(0),
    o_qBar     => OPEN
  );
  FF1: dff PORT MAP(
    i_resetBar => i_resetBar,
    i_d        => nextCount(1),
    i_enable   => ffEnable,
    i_clock    => i_clock,
    o_q        => count(1),
    o_qBar     => OPEN
  );
  FF2: dff PORT MAP(
    i_resetBar => i_resetBar,
    i_d        => nextCount(2),
    i_enable   => ffEnable,
    i_clock    => i_clock,
    o_q        => count(2),
    o_qBar     => OPEN
  );

  -- the machine asks this while the sixth character is being written, which is
  -- before the counter steps, so we compare against five and not four
  o_c5 <= count(2) AND NOT count(1) AND count(0);

  --output
  o_index <= count;

END structural;
