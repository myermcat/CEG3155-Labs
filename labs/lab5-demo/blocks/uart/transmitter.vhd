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

  COMPONENT dff IS
    PORT(
      i_resetBar, i_d, i_enable, i_clock : IN STD_LOGIC;
      o_q, o_qBar : OUT STD_LOGIC);
  END COMPONENT;

  COMPONENT bitCounter IS
    PORT(
      i_clock, i_resetBar, i_clear, i_step : IN STD_LOGIC;
      o_count : OUT STD_LOGIC_VECTOR(2 downto 0);
      o_c3, o_c7 : OUT STD_LOGIC);
  END COMPONENT;

  COMPONENT byteRegister IS
    PORT(
      i_clock, i_resetBar, i_enable : IN STD_LOGIC;
      i_data  : IN  STD_LOGIC_VECTOR(7 downto 0);
      o_value : OUT STD_LOGIC_VECTOR(7 downto 0));
  END COMPONENT;

  COMPONENT txShiftRegister IS
    PORT(
      i_clock, i_resetBar, i_load, i_shift : IN STD_LOGIC;
      i_data : IN  STD_LOGIC_VECTOR(7 downto 0);
      o_bit0 : OUT STD_LOGIC);
  END COMPONENT;

  COMPONENT transmitterFsm IS
    PORT(
      i_clock, i_resetBar, i_bitTick, i_tdrFull, i_c7 : IN STD_LOGIC;
      o_idle, o_start, o_data : OUT STD_LOGIC);
  END COMPONENT;

  SIGNAL divC7, bitTick, bitsC7        : STD_LOGIC;
  SIGNAL idleState, startState, dataState : STD_LOGIC;
  SIGNAL loadTsr, shift, clearBits     : STD_LOGIC;
  SIGNAL tdrFull, tdrFullNext, tsrBit0 : STD_LOGIC;
  SIGNAL tdrValue                      : STD_LOGIC_VECTOR(7 downto 0);

BEGIN

  -- eight sample ticks make one bit time. this counter free runs and the
  -- wrap is the bit tick.
  tickDiv: bitCounter PORT MAP(
    i_clock    => i_clock,
    i_resetBar => i_resetBar,
    i_clear    => '0',
    i_step     => i_s8,
    o_count    => open,
    o_c3       => open,
    o_c7       => divC7
  );

  bitTick <= i_s8 AND divC7;

  ctrl: transmitterFsm PORT MAP(
    i_clock    => i_clock,
    i_resetBar => i_resetBar,
    i_bitTick  => bitTick,
    i_tdrFull  => tdrFull,
    i_c7       => bitsC7,
    o_idle     => idleState,
    o_start    => startState,
    o_data     => dataState
  );

  -- the byte moves out of tdr on the same edge the machine leaves idle
  loadTsr   <= idleState AND tdrFull AND bitTick;
  shift     <= dataState AND bitTick;
  clearBits <= NOT dataState;

  bits: bitCounter PORT MAP(
    i_clock    => i_clock,
    i_resetBar => i_resetBar,
    i_clear    => clearBits,
    i_step     => shift,
    o_count    => open,
    o_c3       => open,
    o_c7       => bitsC7
  );

  tdr: byteRegister PORT MAP(
    i_clock    => i_clock,
    i_resetBar => i_resetBar,
    i_enable   => i_write,
    i_data     => i_data,
    o_value    => tdrValue
  );

  tsr: txShiftRegister PORT MAP(
    i_clock    => i_clock,
    i_resetBar => i_resetBar,
    i_load     => loadTsr,
    i_shift    => shift,
    i_data     => tdrValue,
    o_bit0     => tsrBit0
  );

  -- we hold the full bit rather than the empty one, because reset clears a
  -- flip flop and an empty tdr is what we want out of reset
  tdrFullNext <= (i_write OR tdrFull) AND NOT loadTsr;

  fullReg: dff PORT MAP(
    i_resetBar => i_resetBar,
    i_d        => tdrFullNext,
    i_enable   => '1',
    i_clock    => i_clock,
    o_q        => tdrFull,
    o_qBar     => open
  );

  o_tdre <= NOT tdrFull;

  -- idle and stop hold the line high, start pulls it low, and the data bits
  -- come off the bottom of the shift register
  o_txd <= NOT startState AND (NOT dataState OR tsrBit0);

END structural;
