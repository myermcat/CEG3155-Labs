-- the phase moves once and we watch six characters come out. the uart is stood
-- in for here: tdre drops when we write and comes back after a while, which is
-- what the real transmitter does while a byte is going down the wire.
-- expected for phase 01: M y space S r cr, and for phase 10: M r space S g cr.

LIBRARY ieee;
USE ieee.std_logic_1164.ALL;

ENTITY messageSender_tb IS
END messageSender_tb;

ARCHITECTURE sim OF messageSender_tb IS

  COMPONENT messageSender IS
    PORT(
      i_clock    : IN  STD_LOGIC;
      i_resetBar : IN  STD_LOGIC;
      i_state    : IN  STD_LOGIC_VECTOR(1 downto 0);
      i_tdre     : IN  STD_LOGIC;
      i_invert   : IN  STD_LOGIC;
      o_char     : OUT STD_LOGIC_VECTOR(7 downto 0);
      o_write    : OUT STD_LOGIC);
  END COMPONENT;

  SIGNAL clock    : STD_LOGIC := '0';
  SIGNAL resetBar : STD_LOGIC := '0';
  SIGNAL state    : STD_LOGIC_VECTOR(1 downto 0) := "00";
  SIGNAL tdre     : STD_LOGIC := '1';
  SIGNAL char     : STD_LOGIC_VECTOR(7 downto 0);
  SIGNAL write    : STD_LOGIC;

BEGIN

  uut: messageSender PORT MAP(
    i_clock    => clock,
    i_resetBar => resetBar,
    i_state    => state,
    i_tdre     => tdre,
    i_invert   => '0',
    o_char     => char,
    o_write    => write
  );

  clock <= NOT clock AFTER 5 ns;

  resetBar <= '0', '1' AFTER 12 ns;

  -- main green to main yellow, then on to side green
  state <= "00", "01" AFTER 200 ns, "10" AFTER 2 us;

  -- stand in for the uart: busy for twenty clocks after each write
  busy: PROCESS
  BEGIN
    WAIT UNTIL write = '1';
    tdre <= '0';
    WAIT FOR 200 ns;
    tdre <= '1';
  END PROCESS;

END sim;
