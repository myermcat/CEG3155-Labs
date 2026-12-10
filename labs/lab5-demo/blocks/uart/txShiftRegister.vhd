-- the transmit shift register. a whole byte goes in from tdr on one edge, and
-- after that it walks right one place per bit time, so bit 0 leaves first.
-- the top fills with ones, which is the idle level of the line.

LIBRARY ieee;
USE ieee.std_logic_1164.ALL;

ENTITY txShiftRegister IS
  PORT( -- ports
    i_clock    : IN  STD_LOGIC;
    i_resetBar : IN  STD_LOGIC;
    i_load     : IN  STD_LOGIC;
    i_shift    : IN  STD_LOGIC;
    i_data     : IN  STD_LOGIC_VECTOR(7 downto 0);
    o_bit0     : OUT STD_LOGIC);
END txShiftRegister;

ARCHITECTURE structural OF txShiftRegister IS

  COMPONENT dff IS
    PORT(
      i_resetBar : IN  STD_LOGIC;
      i_d        : IN  STD_LOGIC;
      i_enable   : IN  STD_LOGIC;
      i_clock    : IN  STD_LOGIC;
      o_q        : OUT STD_LOGIC;
      o_qBar     : OUT STD_LOGIC);
  END COMPONENT;

  SIGNAL value    : STD_LOGIC_VECTOR(7 downto 0);
  SIGNAL nextBit  : STD_LOGIC_VECTOR(7 downto 0);
  SIGNAL ffEnable : STD_LOGIC;

BEGIN
  -- loading and shifting never happen on the same edge, so one or of the two
  -- is enough for every stage
  ffEnable <= i_load OR i_shift;

  nextBit(7) <= (i_load AND i_data(7)) OR i_shift;
  nextBit(6) <= (i_load AND i_data(6)) OR (i_shift AND value(7));
  nextBit(5) <= (i_load AND i_data(5)) OR (i_shift AND value(6));
  nextBit(4) <= (i_load AND i_data(4)) OR (i_shift AND value(5));
  nextBit(3) <= (i_load AND i_data(3)) OR (i_shift AND value(4));
  nextBit(2) <= (i_load AND i_data(2)) OR (i_shift AND value(3));
  nextBit(1) <= (i_load AND i_data(1)) OR (i_shift AND value(2));
  nextBit(0) <= (i_load AND i_data(0)) OR (i_shift AND value(1));

  FF7: dff PORT MAP(i_resetBar => i_resetBar, i_d => nextBit(7),
                    i_enable => ffEnable, i_clock => i_clock,
                    o_q => value(7), o_qBar => open);

  FF6: dff PORT MAP(i_resetBar => i_resetBar, i_d => nextBit(6),
                    i_enable => ffEnable, i_clock => i_clock,
                    o_q => value(6), o_qBar => open);

  FF5: dff PORT MAP(i_resetBar => i_resetBar, i_d => nextBit(5),
                    i_enable => ffEnable, i_clock => i_clock,
                    o_q => value(5), o_qBar => open);

  FF4: dff PORT MAP(i_resetBar => i_resetBar, i_d => nextBit(4),
                    i_enable => ffEnable, i_clock => i_clock,
                    o_q => value(4), o_qBar => open);

  FF3: dff PORT MAP(i_resetBar => i_resetBar, i_d => nextBit(3),
                    i_enable => ffEnable, i_clock => i_clock,
                    o_q => value(3), o_qBar => open);

  FF2: dff PORT MAP(i_resetBar => i_resetBar, i_d => nextBit(2),
                    i_enable => ffEnable, i_clock => i_clock,
                    o_q => value(2), o_qBar => open);

  FF1: dff PORT MAP(i_resetBar => i_resetBar, i_d => nextBit(1),
                    i_enable => ffEnable, i_clock => i_clock,
                    o_q => value(1), o_qBar => open);

  FF0: dff PORT MAP(i_resetBar => i_resetBar, i_d => nextBit(0),
                    i_enable => ffEnable, i_clock => i_clock,
                    o_q => value(0), o_qBar => open);

  o_bit0 <= value(0);

END structural;
