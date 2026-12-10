-- the printf of the design. nothing else in the system knows a message exists:
-- the traffic light only knows its phase and the uart only knows one byte at a
-- time, so the counting, the six slots and the ascii all live here.

LIBRARY ieee;
USE ieee.std_logic_1164.ALL;

ENTITY messageSender IS
  PORT( -- ports
    i_clock    : IN  STD_LOGIC;
    i_resetBar : IN  STD_LOGIC;
    i_state    : IN  STD_LOGIC_VECTOR(1 downto 0);  -- from the traffic light
    i_tdre     : IN  STD_LOGIC;                     -- from the uart status
    i_invert   : IN  STD_LOGIC;                     -- side street first
    o_char     : OUT STD_LOGIC_VECTOR(7 downto 0);
    o_write    : OUT STD_LOGIC);
END messageSender;

ARCHITECTURE structural OF messageSender IS

  COMPONENT changeDetect IS
    PORT(
      i_clock    : IN  STD_LOGIC;
      i_resetBar : IN  STD_LOGIC;
      i_select   : IN  STD_LOGIC_VECTOR(1 downto 0);
      o_changed  : OUT STD_LOGIC);
  END COMPONENT;

  COMPONENT senderFsm IS
    PORT(
      i_clock, i_resetBar, i_changed, i_tdre, i_c5 : IN STD_LOGIC;
      o_clearCount, o_write : OUT STD_LOGIC);
  END COMPONENT;

  COMPONENT charCounter IS
    PORT(
      i_clock    : IN  STD_LOGIC;
      i_resetBar : IN  STD_LOGIC;
      i_clear    : IN  STD_LOGIC;
      i_step     : IN  STD_LOGIC;
      o_index    : OUT STD_LOGIC_VECTOR(2 downto 0);
      o_c5       : OUT STD_LOGIC);
  END COMPONENT;

  COMPONENT charLookup IS
    PORT(
      i_index : IN  STD_LOGIC_VECTOR(2 downto 0);
      i_state : IN  STD_LOGIC_VECTOR(1 downto 0);
      i_invert: IN  STD_LOGIC;
      o_char  : OUT STD_LOGIC_VECTOR(7 downto 0));
  END COMPONENT;

  SIGNAL changed, clearCount, write, c5 : STD_LOGIC;
  SIGNAL index : STD_LOGIC_VECTOR(2 downto 0);

BEGIN

  chg: changeDetect PORT MAP(
    i_clock    => i_clock,
    i_resetBar => i_resetBar,
    i_select   => i_state,
    o_changed  => changed
  );

  ctrl: senderFsm PORT MAP(
    i_clock      => i_clock,
    i_resetBar   => i_resetBar,
    i_changed    => changed,
    i_tdre       => i_tdre,
    i_c5         => c5,
    o_clearCount => clearCount,
    o_write      => write
  );

  -- the same pulse writes the byte and moves the counter on
  cnt: charCounter PORT MAP(
    i_clock    => i_clock,
    i_resetBar => i_resetBar,
    i_clear    => clearCount,
    i_step     => write,
    o_index    => index,
    o_c5       => c5
  );

  look: charLookup PORT MAP(
    i_index  => index,
    i_state  => i_state,
    i_invert => i_invert,
    o_char   => o_char
  );

  --output
  o_write <= write;

END structural;
