-- eight bit register with an enable. tdr and rdr are both one of these, and
-- so is the framing error bit's neighbour in the status word.

LIBRARY ieee;
USE ieee.std_logic_1164.ALL;

ENTITY byteRegister IS
  PORT( -- ports
    i_clock    : IN  STD_LOGIC;
    i_resetBar : IN  STD_LOGIC;
    i_enable   : IN  STD_LOGIC;
    i_data     : IN  STD_LOGIC_VECTOR(7 downto 0);
    o_value    : OUT STD_LOGIC_VECTOR(7 downto 0));
END byteRegister;

ARCHITECTURE structural OF byteRegister IS

  COMPONENT dff IS
    PORT(
      i_resetBar : IN  STD_LOGIC;
      i_d        : IN  STD_LOGIC;
      i_enable   : IN  STD_LOGIC;
      i_clock    : IN  STD_LOGIC;
      o_q        : OUT STD_LOGIC;
      o_qBar     : OUT STD_LOGIC);
  END COMPONENT;

  SIGNAL value : STD_LOGIC_VECTOR(7 downto 0);

BEGIN
  FF7: dff PORT MAP(i_resetBar => i_resetBar, i_d => i_data(7),
                    i_enable => i_enable, i_clock => i_clock,
                    o_q => value(7), o_qBar => open);

  FF6: dff PORT MAP(i_resetBar => i_resetBar, i_d => i_data(6),
                    i_enable => i_enable, i_clock => i_clock,
                    o_q => value(6), o_qBar => open);

  FF5: dff PORT MAP(i_resetBar => i_resetBar, i_d => i_data(5),
                    i_enable => i_enable, i_clock => i_clock,
                    o_q => value(5), o_qBar => open);

  FF4: dff PORT MAP(i_resetBar => i_resetBar, i_d => i_data(4),
                    i_enable => i_enable, i_clock => i_clock,
                    o_q => value(4), o_qBar => open);

  FF3: dff PORT MAP(i_resetBar => i_resetBar, i_d => i_data(3),
                    i_enable => i_enable, i_clock => i_clock,
                    o_q => value(3), o_qBar => open);

  FF2: dff PORT MAP(i_resetBar => i_resetBar, i_d => i_data(2),
                    i_enable => i_enable, i_clock => i_clock,
                    o_q => value(2), o_qBar => open);

  FF1: dff PORT MAP(i_resetBar => i_resetBar, i_d => i_data(1),
                    i_enable => i_enable, i_clock => i_clock,
                    o_q => value(1), o_qBar => open);

  FF0: dff PORT MAP(i_resetBar => i_resetBar, i_d => i_data(0),
                    i_enable => i_enable, i_clock => i_clock,
                    o_q => value(0), o_qBar => open);

  o_value <= value;

END structural;
