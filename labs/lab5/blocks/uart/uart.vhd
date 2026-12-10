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

  -- TODO

BEGIN

END structural;
