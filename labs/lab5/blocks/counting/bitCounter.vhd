-- three bit counter for the uart. it is used three times: once to divide the
-- sample tick down to one tick a bit, once to count the eight data bits going
-- out, and once to find the middle of a bit coming in.
-- the comparisons are here and not in the machines, so a machine sees one bit
-- per question instead of three bits of count.

LIBRARY ieee;
USE ieee.std_logic_1164.ALL;

ENTITY bitCounter IS
  PORT( -- ports
    i_clock    : IN  STD_LOGIC;
    i_resetBar : IN  STD_LOGIC;
    i_clear    : IN  STD_LOGIC;
    i_step     : IN  STD_LOGIC;
    o_count    : OUT STD_LOGIC_VECTOR(2 downto 0);
    o_c3       : OUT STD_LOGIC;   -- four samples, half a bit
    o_c7       : OUT STD_LOGIC);  -- eight samples, a whole bit
END bitCounter;

ARCHITECTURE structural OF bitCounter IS

  -- TODO

BEGIN

END structural;
