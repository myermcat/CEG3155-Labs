-- the uart. one baud rate generator feeds both halves, so the transmitter and
-- the receiver measure a bit the same way, and nothing else is shared.

LIBRARY ieee;
USE ieee.std_logic_1164.ALL;

ENTITY uart IS
  PORT( -- ports
    i_clock    : IN  STD_LOGIC;
    i_resetBar : IN  STD_LOGIC;
    i_data     : IN  STD_LOGIC_VECTOR(7 downto 0);
    i_write    : IN  STD_LOGIC;
    o_tdre     : OUT STD_LOGIC;
    i_rxd      : IN  STD_LOGIC;
    o_txd      : OUT STD_LOGIC;
    i_read     : IN  STD_LOGIC;
    o_rdr      : OUT STD_LOGIC_VECTOR(7 downto 0);
    o_rdrf     : OUT STD_LOGIC;
    o_fe       : OUT STD_LOGIC;
    o_oe       : OUT STD_LOGIC;
    o_received : OUT STD_LOGIC);
END uart;

ARCHITECTURE structural OF uart IS

  COMPONENT baudGenerator IS
    PORT(
      i_clock, i_resetBar : IN STD_LOGIC;
      o_s8 : OUT STD_LOGIC);
  END COMPONENT;

  COMPONENT transmitter IS
    PORT(
      i_clock, i_resetBar, i_s8 : IN STD_LOGIC;
      i_data  : IN  STD_LOGIC_VECTOR(7 downto 0);
      i_write : IN  STD_LOGIC;
      o_tdre, o_txd : OUT STD_LOGIC);
  END COMPONENT;

  COMPONENT receiver IS
    PORT(
      i_clock, i_resetBar, i_s8, i_rxd, i_read : IN STD_LOGIC;
      o_data : OUT STD_LOGIC_VECTOR(7 downto 0);
      o_rdrf, o_fe, o_oe, o_received : OUT STD_LOGIC);
  END COMPONENT;

  SIGNAL s8 : STD_LOGIC;

BEGIN

  baud: baudGenerator PORT MAP(
    i_clock    => i_clock,
    i_resetBar => i_resetBar,
    o_s8       => s8
  );

  tx: transmitter PORT MAP(
    i_clock    => i_clock,
    i_resetBar => i_resetBar,
    i_s8       => s8,
    i_data     => i_data,
    i_write    => i_write,
    o_tdre     => o_tdre,
    o_txd      => o_txd
  );

  rx: receiver PORT MAP(
    i_clock    => i_clock,
    i_resetBar => i_resetBar,
    i_s8       => s8,
    i_rxd      => i_rxd,
    i_read     => i_read,
    o_data     => o_rdr,
    o_rdrf     => o_rdrf,
    o_fe       => o_fe,
    o_oe       => o_oe,
    o_received => o_received
  );

END structural;
