-- the transmitter on its own, with the real baud generator behind it. M goes
-- out, and y is written as soon as tdr is free, which is while M is still on
-- the line.

LIBRARY ieee;
USE ieee.std_logic_1164.ALL;

ENTITY transmitter_tb IS
END transmitter_tb;

ARCHITECTURE sim OF transmitter_tb IS

  COMPONENT baudGenerator IS
    PORT(
      i_clock, i_resetBar : IN STD_LOGIC;
      o_s8 : OUT STD_LOGIC);
  END COMPONENT;

  COMPONENT transmitter IS
    PORT(
      i_clock, i_resetBar, i_s8, i_write : IN STD_LOGIC;
      i_data : IN  STD_LOGIC_VECTOR(7 downto 0);
      o_tdre, o_txd : OUT STD_LOGIC);
  END COMPONENT;

  SIGNAL clock    : STD_LOGIC := '0';
  SIGNAL resetBar : STD_LOGIC := '0';
  SIGNAL s8       : STD_LOGIC;
  SIGNAL data     : STD_LOGIC_VECTOR(7 downto 0) := "01001101";  -- M
  SIGNAL write    : STD_LOGIC := '0';
  SIGNAL tdre, txd : STD_LOGIC;

BEGIN

  baud : baudGenerator PORT MAP(
    i_clock => clock, i_resetBar => resetBar, o_s8 => s8);

  uut : transmitter PORT MAP(
    i_clock => clock, i_resetBar => resetBar, i_s8 => s8,
    i_data => data, i_write => write,
    o_tdre => tdre, o_txd => txd);

  clock <= NOT clock AFTER 5 ns;
  resetBar <= '0', '1' AFTER 12 ns;

  -- we poll tdre on the clock. waiting on an event would hang here, since
  -- tdre is already high out of reset and never moves until we write.
  stim : PROCESS
  BEGIN
    WAIT FOR 100 ns;
    data <= "01001101";

    LOOP
      WAIT UNTIL clock = '1';
      EXIT WHEN tdre = '1';
    END LOOP;
    write <= '1';
    WAIT UNTIL clock = '1';
    write <= '0';

    LOOP
      WAIT UNTIL clock = '1';
      EXIT WHEN tdre = '1';
    END LOOP;
    data  <= "01111001";   -- y
    write <= '1';
    WAIT UNTIL clock = '1';
    write <= '0';

    WAIT;
  END PROCESS;

END sim;
