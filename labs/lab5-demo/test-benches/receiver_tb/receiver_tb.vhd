-- the receiver on its own. we drive rxd by hand at one bit every 26.08 us,
-- which is the same 326 cycle divisor the receiver counts with. a short dip
-- goes first, so we can see it leave idle and come straight back.

LIBRARY ieee;
USE ieee.std_logic_1164.ALL;

ENTITY receiver_tb IS
END receiver_tb;

ARCHITECTURE sim OF receiver_tb IS

  COMPONENT baudGenerator IS
    PORT(
      i_clock, i_resetBar : IN STD_LOGIC;
      o_s8 : OUT STD_LOGIC);
  END COMPONENT;

  COMPONENT receiver IS
    PORT(
      i_clock, i_resetBar, i_s8, i_rxd, i_read : IN STD_LOGIC;
      o_data : OUT STD_LOGIC_VECTOR(7 downto 0);
      o_rdrf, o_fe, o_oe, o_received : OUT STD_LOGIC);
  END COMPONENT;

  CONSTANT bitTime : TIME := 26080 ns;   -- 8 * 326 * 10 ns

  SIGNAL clock    : STD_LOGIC := '0';
  SIGNAL resetBar : STD_LOGIC := '0';
  SIGNAL s8       : STD_LOGIC;
  SIGNAL rxd      : STD_LOGIC := '1';
  SIGNAL read     : STD_LOGIC := '0';
  SIGNAL rdr      : STD_LOGIC_VECTOR(7 downto 0);
  SIGNAL rdrf, fe, oe, received : STD_LOGIC;

BEGIN

  baud : baudGenerator PORT MAP(
    i_clock => clock, i_resetBar => resetBar, o_s8 => s8);

  uut : receiver PORT MAP(
    i_clock => clock, i_resetBar => resetBar, i_s8 => s8,
    i_rxd => rxd, i_read => read,
    o_data => rdr, o_rdrf => rdrf, o_fe => fe, o_oe => oe,
    o_received => received);

  clock <= NOT clock AFTER 5 ns;
  resetBar <= '0', '1' AFTER 12 ns;

  stim : PROCESS

    -- one frame: start low, eight bits least significant first, stop high
    PROCEDURE sendFrame (byte : IN STD_LOGIC_VECTOR(7 downto 0)) IS
    BEGIN
      rxd <= '0';
      WAIT FOR bitTime;
      FOR i IN 0 TO 7 LOOP
        rxd <= byte(i);
        WAIT FOR bitTime;
      END LOOP;
      rxd <= '1';
      WAIT FOR bitTime;
    END PROCEDURE;

  BEGIN
    WAIT FOR 20 us;

    -- a dip of two microseconds, which is a quarter of a bit
    rxd <= '0';
    WAIT FOR 2 us;
    rxd <= '1';
    WAIT FOR 40 us;

    sendFrame("01001101");   -- M
    WAIT FOR 20 us;

    -- read it, so the next one does not raise the overrun bit
    WAIT UNTIL clock = '1';
    read <= '1';
    WAIT UNTIL clock = '1';
    read <= '0';
    WAIT FOR 20 us;

    sendFrame("01111001");   -- y
    WAIT FOR 40 us;

    WAIT;
  END PROCESS;

END sim;
