-- the transmitter. a byte written into tdr is copied into the shift register
-- one bit time later, and then the line carries a start bit, the eight data
-- bits least significant first, and a stop bit.
-- tdr is kept apart from the shift register so the next character can be
-- written while this one is still going down the wire.

LIBRARY ieee;
USE ieee.std_logic_1164.ALL;

ENTITY transmitter IS
  PORT( -- ports
    i_clock    : IN  STD_LOGIC;
    i_resetBar : IN  STD_LOGIC;
    i_s8       : IN  STD_LOGIC;                     -- eight of these a bit
    i_data     : IN  STD_LOGIC_VECTOR(7 downto 0);
    i_write    : IN  STD_LOGIC;                     -- write i_data into tdr
    o_tdre     : OUT STD_LOGIC;                     -- tdr is free
    o_txd      : OUT STD_LOGIC);
END transmitter;

ARCHITECTURE structural OF transmitter IS

  -- TODO

BEGIN

END structural;
