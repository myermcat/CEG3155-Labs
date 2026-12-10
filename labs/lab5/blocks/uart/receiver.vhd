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

  COMPONENT shiftRegister IS
    PORT(
      i_clock, i_resetBar, i_shift, i_serial : IN STD_LOGIC;
      o_value : OUT STD_LOGIC_VECTOR(7 downto 0));
  END COMPONENT;

  COMPONENT byteRegister IS
    PORT(
      i_clock, i_resetBar, i_enable : IN STD_LOGIC;
      i_data  : IN  STD_LOGIC_VECTOR(7 downto 0);
      o_value : OUT STD_LOGIC_VECTOR(7 downto 0));
  END COMPONENT;

  COMPONENT receiverFsm IS
    PORT(
      i_clock, i_resetBar, i_rxd, i_sp3, i_sp7, i_b7 : IN STD_LOGIC;
      o_idle, o_start, o_data, o_stop : OUT STD_LOGIC);
  END COMPONENT;

  SIGNAL rxdMeta, rxd                   : STD_LOGIC;
  SIGNAL sampC3, sampC7, sp3, sp7       : STD_LOGIC;
  SIGNAL clearSamples, clearBits        : STD_LOGIC;
  SIGNAL shift, bitsC7                  : STD_LOGIC;
  SIGNAL idleState, startState          : STD_LOGIC;
  SIGNAL dataState, stopState           : STD_LOGIC;
  SIGNAL rdrLoad, rdrf, rdrfNext        : STD_LOGIC;
  SIGNAL oe, oeNext                     : STD_LOGIC;
  SIGNAL rsrValue                       : STD_LOGIC_VECTOR(7 downto 0);

BEGIN

  -- rxd comes from a pin and has nothing to do with our clock, so it goes
  -- through two flip flops before anything reads it
  syncA: dff PORT MAP(i_resetBar => i_resetBar, i_d => i_rxd,
                      i_enable => '1', i_clock => i_clock,
                      o_q => rxdMeta, o_qBar => open);

  syncB: dff PORT MAP(i_resetBar => i_resetBar, i_d => rxdMeta,
                      i_enable => '1', i_clock => i_clock,
                      o_q => rxd, o_qBar => open);

  -- held at zero while the line is idle, so the count starts from the edge
  clearSamples <= idleState OR (startState AND sp3);

  samples: bitCounter PORT MAP(
    i_clock    => i_clock,
    i_resetBar => i_resetBar,
    i_clear    => clearSamples,
    i_step     => i_s8,
    o_count    => open,
    o_c3       => sampC3,
    o_c7       => sampC7
  );

  sp3 <= i_s8 AND sampC3;
  sp7 <= i_s8 AND sampC7;

  ctrl: receiverFsm PORT MAP(
    i_clock    => i_clock,
    i_resetBar => i_resetBar,
    i_rxd      => rxd,
    i_sp3      => sp3,
    i_sp7      => sp7,
    i_b7       => bitsC7,
    o_idle     => idleState,
    o_start    => startState,
    o_data     => dataState,
    o_stop     => stopState
  );

  shift     <= dataState AND sp7;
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

  -- the bit arriving goes in at the top and walks down, so the first bit of
  -- the frame ends up at the bottom, which is where the least significant bit
  -- belongs
  rsr: shiftRegister PORT MAP(
    i_clock    => i_clock,
    i_resetBar => i_resetBar,
    i_shift    => shift,
    i_serial   => rxd,
    o_value    => rsrValue
  );

  rdrLoad <= stopState AND sp7;

  rdr: byteRegister PORT MAP(
    i_clock    => i_clock,
    i_resetBar => i_resetBar,
    i_enable   => rdrLoad,
    i_data     => rsrValue,
    o_value    => o_data
  );

  rdrfNext <= (rdrLoad OR rdrf) AND NOT i_read;

  fullReg: dff PORT MAP(i_resetBar => i_resetBar, i_d => rdrfNext,
                        i_enable => '1', i_clock => i_clock,
                        o_q => rdrf, o_qBar => open);

  -- the stop bit is known by where it is and not by what it is, so a zero in
  -- that slot is the framing error
  feReg: dff PORT MAP(i_resetBar => i_resetBar, i_d => NOT rxd,
                      i_enable => rdrLoad, i_clock => i_clock,
                      o_q => o_fe, o_qBar => open);

  -- a second character arriving before the first was read loses one of them
  oeNext <= (rdrLoad AND rdrf) OR (oe AND NOT i_read);

  oeReg: dff PORT MAP(i_resetBar => i_resetBar, i_d => oeNext,
                      i_enable => '1', i_clock => i_clock,
                      o_q => oe, o_qBar => open);

  o_rdrf     <= rdrf;
  o_oe       <= oe;
  o_received <= rdrLoad;

END structural;
