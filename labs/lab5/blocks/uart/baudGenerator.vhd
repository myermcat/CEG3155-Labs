-- the sample tick. we count 326 cycles of the 100 mhz clock and pulse for one
-- of them, which gives 306748 hz, eight times 38400 baud and 0.15 percent off.
-- the receiver samples on this tick and the transmitter counts eight of them
-- for one bit, so nothing anywhere runs on a second clock.

LIBRARY ieee;
USE ieee.std_logic_1164.ALL;

ENTITY baudGenerator IS
  PORT( -- ports
    i_clock    : IN  STD_LOGIC;
    i_resetBar : IN  STD_LOGIC;
    o_s8       : OUT STD_LOGIC);
END baudGenerator;

ARCHITECTURE structural OF baudGenerator IS

  COMPONENT dff IS
    PORT(
      i_resetBar : IN  STD_LOGIC;
      i_d        : IN  STD_LOGIC;
      i_enable   : IN  STD_LOGIC;
      i_clock    : IN  STD_LOGIC;
      o_q        : OUT STD_LOGIC;
      o_qBar     : OUT STD_LOGIC);
  END COMPONENT;

  SIGNAL count     : STD_LOGIC_VECTOR(8 downto 0);
  SIGNAL carry     : STD_LOGIC_VECTOR(7 downto 0);
  SIGNAL incCount  : STD_LOGIC_VECTOR(8 downto 0);
  SIGNAL nextCount : STD_LOGIC_VECTOR(8 downto 0);
  SIGNAL atMax     : STD_LOGIC;

BEGIN
  -- carry chain of the plus one
  carry(0) <= count(0);
  carry(1) <= carry(0) AND count(1);
  carry(2) <= carry(1) AND count(2);
  carry(3) <= carry(2) AND count(3);
  carry(4) <= carry(3) AND count(4);
  carry(5) <= carry(4) AND count(5);
  carry(6) <= carry(5) AND count(6);
  carry(7) <= carry(6) AND count(7);

  incCount(0) <= NOT count(0);
  incCount(1) <= count(1) XOR carry(0);
  incCount(2) <= count(2) XOR carry(1);
  incCount(3) <= count(3) XOR carry(2);
  incCount(4) <= count(4) XOR carry(3);
  incCount(5) <= count(5) XOR carry(4);
  incCount(6) <= count(6) XOR carry(5);
  incCount(7) <= count(7) XOR carry(6);
  incCount(8) <= count(8) XOR carry(7);

  -- 325 is 101000101, the last count before we wrap
  atMax <= count(8) AND NOT count(7) AND count(6) AND NOT count(5)
           AND NOT count(4) AND NOT count(3) AND count(2) AND NOT count(1)
           AND count(0);

  -- wrapping clears every bit, so the period is 326 cycles
  nextCount(0) <= incCount(0) AND NOT atMax;
  nextCount(1) <= incCount(1) AND NOT atMax;
  nextCount(2) <= incCount(2) AND NOT atMax;
  nextCount(3) <= incCount(3) AND NOT atMax;
  nextCount(4) <= incCount(4) AND NOT atMax;
  nextCount(5) <= incCount(5) AND NOT atMax;
  nextCount(6) <= incCount(6) AND NOT atMax;
  nextCount(7) <= incCount(7) AND NOT atMax;
  nextCount(8) <= incCount(8) AND NOT atMax;

  FF0: dff PORT MAP(
    i_resetBar => i_resetBar,
    i_d        => nextCount(0),
    i_enable   => '1',
    i_clock    => i_clock,
    o_q        => count(0),
    o_qBar     => OPEN
  );
  FF1: dff PORT MAP(
    i_resetBar => i_resetBar,
    i_d        => nextCount(1),
    i_enable   => '1',
    i_clock    => i_clock,
    o_q        => count(1),
    o_qBar     => OPEN
  );
  FF2: dff PORT MAP(
    i_resetBar => i_resetBar,
    i_d        => nextCount(2),
    i_enable   => '1',
    i_clock    => i_clock,
    o_q        => count(2),
    o_qBar     => OPEN
  );
  FF3: dff PORT MAP(
    i_resetBar => i_resetBar,
    i_d        => nextCount(3),
    i_enable   => '1',
    i_clock    => i_clock,
    o_q        => count(3),
    o_qBar     => OPEN
  );
  FF4: dff PORT MAP(
    i_resetBar => i_resetBar,
    i_d        => nextCount(4),
    i_enable   => '1',
    i_clock    => i_clock,
    o_q        => count(4),
    o_qBar     => OPEN
  );
  FF5: dff PORT MAP(
    i_resetBar => i_resetBar,
    i_d        => nextCount(5),
    i_enable   => '1',
    i_clock    => i_clock,
    o_q        => count(5),
    o_qBar     => OPEN
  );
  FF6: dff PORT MAP(
    i_resetBar => i_resetBar,
    i_d        => nextCount(6),
    i_enable   => '1',
    i_clock    => i_clock,
    o_q        => count(6),
    o_qBar     => OPEN
  );
  FF7: dff PORT MAP(
    i_resetBar => i_resetBar,
    i_d        => nextCount(7),
    i_enable   => '1',
    i_clock    => i_clock,
    o_q        => count(7),
    o_qBar     => OPEN
  );
  FF8: dff PORT MAP(
    i_resetBar => i_resetBar,
    i_d        => nextCount(8),
    i_enable   => '1',
    i_clock    => i_clock,
    o_q        => count(8),
    o_qBar     => OPEN
  );

  -- one cycle high out of every 326
  o_s8 <= atMax;

END structural;
