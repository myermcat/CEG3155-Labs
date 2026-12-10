-- three states, two flip flops. idle waits for the phase to change, wait reads
-- the ready bit, write hands one character over. 11 is unreachable from reset,
-- and every term names its own state, so if the pair ever did land there it
-- falls straight back to idle instead of sticking.

LIBRARY ieee;
USE ieee.std_logic_1164.ALL;

ENTITY senderFsm IS
  PORT( -- ports
    i_clock      : IN  STD_LOGIC;
    i_resetBar   : IN  STD_LOGIC;
    i_changed    : IN  STD_LOGIC;   -- the phase number moved
    i_tdre       : IN  STD_LOGIC;   -- the uart will take a byte
    i_c5         : IN  STD_LOGIC;   -- that was the sixth character
    o_clearCount : OUT STD_LOGIC;
    o_write      : OUT STD_LOGIC);
END senderFsm;

ARCHITECTURE rtl OF senderFsm IS
  signal y2, y1   : std_logic;
  signal Y2n, Y1n : std_logic;

  component dff
    port(
      i_resetBar, i_d, i_enable, i_clock : in std_logic;
      o_q, o_qBar : out std_logic);
  end component;

BEGIN

  Y2n <= not(y2) and y1 and i_tdre;
  Y1n <= (not(y2) and not(y1) and i_changed) or (not(y2) and y1 and not(i_tdre))
      or (y2 and not(y1) and not(i_c5));

  y2_dff: dff
    port map(
      i_resetBar => i_resetBar,
      i_d        => Y2n,
      i_enable   => '1',
      i_clock    => i_clock,
      o_q        => y2,
      o_qBar     => open);

  y1_dff: dff
    port map(
      i_resetBar => i_resetBar,
      i_d        => Y1n,
      i_enable   => '1',
      i_clock    => i_clock,
      o_q        => y1,
      o_qBar     => open);

  -- moore outputs, straight off the flip flops
  o_clearCount <= y2 nor y1;

  o_write      <= y2;

END rtl;
