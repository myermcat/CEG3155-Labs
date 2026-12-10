-- the receiver. the line carries no clock, so the falling edge of the start
-- bit is the only thing we are given and everything after it is counted:
-- four samples to reach the middle of the start bit, then one sample every
-- eight, which puts every reading in the middle of its bit.

LIBRARY ieee;
USE ieee.std_logic_1164.ALL;

ENTITY receiver IS
  PORT( -- ports
    i_clock    : IN  STD_LOGIC;
    i_resetBar : IN  STD_LOGIC;
    i_s8       : IN  STD_LOGIC;                     -- eight of these a bit
    i_rxd      : IN  STD_LOGIC;
    i_read     : IN  STD_LOGIC;                     -- rdr has been read
    o_data     : OUT STD_LOGIC_VECTOR(7 downto 0);  -- rdr
    o_rdrf     : OUT STD_LOGIC;                     -- rdr holds a character
    o_fe       : OUT STD_LOGIC;                     -- the stop bit was low
    o_oe       : OUT STD_LOGIC;                     -- rdr was overwritten
    o_received : OUT STD_LOGIC);                    -- one clock, a byte landed
END receiver;

ARCHITECTURE structural OF receiver IS

  -- TODO

BEGIN

END structural;
