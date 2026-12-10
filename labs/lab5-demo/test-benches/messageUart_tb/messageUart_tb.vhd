-- the whole chain from a phase change to the serial line. the traffic light is
-- left out because its periods are seconds long, so the phase number is driven
-- here instead and txd is watched for the six characters.

LIBRARY ieee;
USE ieee.std_logic_1164.ALL;

ENTITY messageUart_tb IS
END messageUart_tb;

ARCHITECTURE sim OF messageUart_tb IS

  COMPONENT messageSender IS
    PORT(
      i_clock, i_resetBar, i_tdre, i_invert : IN STD_LOGIC;
      i_state : IN  STD_LOGIC_VECTOR(1 downto 0);
      o_char  : OUT STD_LOGIC_VECTOR(7 downto 0);
      o_write : OUT STD_LOGIC);
  END COMPONENT;

  COMPONENT uart IS
    PORT(
      i_clock, i_resetBar, i_write, i_rxd, i_read : IN STD_LOGIC;
      i_data : IN  STD_LOGIC_VECTOR(7 downto 0);
      o_tdre, o_txd : OUT STD_LOGIC;
      o_rdr  : OUT STD_LOGIC_VECTOR(7 downto 0);
      o_rdrf, o_fe, o_oe, o_received : OUT STD_LOGIC);
  END COMPONENT;

  SIGNAL clock    : STD_LOGIC := '0';
  SIGNAL resetBar : STD_LOGIC := '0';
  SIGNAL state    : STD_LOGIC_VECTOR(1 downto 0) := "00";
  SIGNAL char     : STD_LOGIC_VECTOR(7 downto 0);
  SIGNAL write, tdre, txd : STD_LOGIC;

BEGIN

  sender: messageSender PORT MAP(
    i_clock    => clock,
    i_resetBar => resetBar,
    i_state    => state,
    i_tdre     => tdre,
    i_invert   => '0',
    o_char     => char,
    o_write    => write
  );

  theUart: uart PORT MAP(
    i_clock    => clock,
    i_resetBar => resetBar,
    i_data     => char,
    i_write    => write,
    o_tdre     => tdre,
    i_rxd      => '1',
    o_txd      => txd,
    i_read     => '0',
    o_rdr      => open,
    o_rdrf     => open,
    o_fe       => open,
    o_oe       => open,
    o_received => open
  );

  clock <= NOT clock AFTER 5 ns;

  resetBar <= '0', '1' AFTER 12 ns;

  -- main green to main yellow, which is the message My Sr
  state <= "00", "01" AFTER 1 us;

END sim;
