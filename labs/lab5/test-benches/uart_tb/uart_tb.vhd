-- txd is wired straight back into rxd, so whatever the transmitter puts on the
-- line the receiver has to read back. two characters go out, M and y, the
-- second one written while the first is still shifting.

LIBRARY ieee;
USE ieee.std_logic_1164.ALL;

ENTITY uart_tb IS
END uart_tb;

ARCHITECTURE sim OF uart_tb IS

  COMPONENT uart IS
    PORT(
      i_clock, i_resetBar, i_write, i_rxd, i_read : IN STD_LOGIC;
      i_data : IN  STD_LOGIC_VECTOR(7 downto 0);
      o_tdre, o_txd : OUT STD_LOGIC;
      o_rdr  : OUT STD_LOGIC_VECTOR(7 downto 0);
      o_rdrf, o_fe, o_oe, o_received : OUT STD_LOGIC);
  END COMPONENT;

  SIGNAL clock    : STD_LOGIC := '0';
  SIGNAL resetBar : STD_LOGIC := '0';
  SIGNAL data     : STD_LOGIC_VECTOR(7 downto 0) := "01001101";  -- M
  SIGNAL write    : STD_LOGIC := '0';
  SIGNAL tdre, txd, rdrf, fe, oe, received : STD_LOGIC;
  SIGNAL rdr      : STD_LOGIC_VECTOR(7 downto 0);

BEGIN

  uut: uart PORT MAP(
    i_clock    => clock,
    i_resetBar => resetBar,
    i_data     => data,
    i_write    => write,
    o_tdre     => tdre,
    i_rxd      => txd,          -- the loopback
    o_txd      => txd,
    i_read     => received,
    o_rdr      => rdr,
    o_rdrf     => rdrf,
    o_fe       => fe,
    o_oe       => oe,
    o_received => received
  );

  clock <= NOT clock AFTER 5 ns;

  resetBar <= '0', '1' AFTER 12 ns;

  -- M goes out first, and y is written as soon as tdr is free again, which is
  -- while M is still on the line. that is the double buffering working.
  stim: PROCESS
  BEGIN
    WAIT FOR 100 ns;
    data <= "01001101";

    LOOP
      WAIT UNTIL clock = '1';
      EXIT WHEN tdre = '1';
    END LOOP;
    write <= '1';
    WAIT UNTIL clock = '1';
    write <= '0';

    LOOP
      WAIT UNTIL clock = '1';
      EXIT WHEN tdre = '1';
    END LOOP;
    data  <= "01111001";
    write <= '1';
    WAIT UNTIL clock = '1';
    write <= '0';

    WAIT;
  END PROCESS;

END sim;
