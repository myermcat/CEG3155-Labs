-- the character counter. we step it eight times and watch c5, which has to
-- come up while the count still reads 5, then clear it back to zero.

LIBRARY ieee;
USE ieee.std_logic_1164.ALL;

ENTITY charCounter_tb IS
END charCounter_tb;

ARCHITECTURE sim OF charCounter_tb IS

  COMPONENT charCounter IS
    PORT(
      i_clock, i_resetBar, i_clear, i_step : IN STD_LOGIC;
      o_index : OUT STD_LOGIC_VECTOR(2 downto 0);
      o_c5    : OUT STD_LOGIC);
  END COMPONENT;

  SIGNAL clock    : STD_LOGIC := '0';
  SIGNAL resetBar : STD_LOGIC := '0';
  SIGNAL clear    : STD_LOGIC := '0';
  SIGNAL step     : STD_LOGIC := '0';
  SIGNAL index    : STD_LOGIC_VECTOR(2 downto 0);
  SIGNAL c5       : STD_LOGIC;

BEGIN

  uut : charCounter PORT MAP(
    i_clock => clock, i_resetBar => resetBar,
    i_clear => clear, i_step => step,
    o_index => index, o_c5 => c5);

  clock <= NOT clock AFTER 5 ns;
  resetBar <= '0', '1' AFTER 12 ns;

  stim : PROCESS
  BEGIN
    WAIT FOR 50 ns;

    -- eight steps, one per clock
    FOR i IN 0 TO 7 LOOP
      WAIT UNTIL clock = '1';
      step <= '1';
      WAIT UNTIL clock = '1';
      step <= '0';
    END LOOP;

    -- and back to zero
    WAIT UNTIL clock = '1';
    clear <= '1';
    WAIT UNTIL clock = '1';
    WAIT UNTIL clock = '1';
    clear <= '0';

    WAIT FOR 100 ns;
    WAIT;
  END PROCESS;

END sim;
