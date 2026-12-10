-- the sender machine on its own. the uart and the counter are driven by hand
-- so we can see it walk idle, wait, write, wait, write and leave on c5.

LIBRARY ieee;
USE ieee.std_logic_1164.ALL;

ENTITY senderFsm_tb IS
END senderFsm_tb;

ARCHITECTURE sim OF senderFsm_tb IS

  COMPONENT senderFsm IS
    PORT(
      i_clock, i_resetBar, i_changed, i_tdre, i_c5 : IN STD_LOGIC;
      o_clearCount, o_write : OUT STD_LOGIC);
  END COMPONENT;

  SIGNAL clock    : STD_LOGIC := '0';
  SIGNAL resetBar : STD_LOGIC := '0';
  SIGNAL changed  : STD_LOGIC := '0';
  SIGNAL tdre     : STD_LOGIC := '0';
  SIGNAL c5       : STD_LOGIC := '0';
  SIGNAL clearCount, write : STD_LOGIC;

BEGIN

  uut : senderFsm PORT MAP(
    i_clock => clock, i_resetBar => resetBar,
    i_changed => changed, i_tdre => tdre, i_c5 => c5,
    o_clearCount => clearCount, o_write => write);

  clock <= NOT clock AFTER 5 ns;
  resetBar <= '0', '1' AFTER 12 ns;

  stim : PROCESS
  BEGIN
    WAIT FOR 50 ns;

    -- nothing has happened yet, so it holds in idle with the counter cleared
    WAIT FOR 50 ns;

    -- the phase moves. one clock of changed is all it gets
    WAIT UNTIL clock = '1';
    changed <= '1';
    WAIT UNTIL clock = '1';
    changed <= '0';

    -- the uart is busy for a while, so it has to sit in wait
    WAIT FOR 100 ns;

    -- five characters go out, each one after tdre comes back
    FOR i IN 0 TO 4 LOOP
      WAIT UNTIL clock = '1';
      tdre <= '1';
      WAIT UNTIL clock = '1';
      WAIT UNTIL clock = '1';
      tdre <= '0';
      WAIT FOR 60 ns;
    END LOOP;

    -- the sixth one, with c5 up, so it goes back to idle
    c5 <= '1';
    WAIT UNTIL clock = '1';
    tdre <= '1';
    WAIT UNTIL clock = '1';
    WAIT UNTIL clock = '1';
    tdre <= '0';
    WAIT FOR 60 ns;
    c5 <= '0';

    WAIT FOR 100 ns;
    WAIT;
  END PROCESS;

END sim;
