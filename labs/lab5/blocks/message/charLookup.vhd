-- the message itself, built out of gates. there is no text stored anywhere in
-- the design, so the six bytes are made from the index, the phase and the
-- invert bit.
-- only two characters are ever needed at a time, a street letter and a colour,
-- because slots 0 and 3 are both letters and slots 1 and 4 are both colours.
-- each block is built once and the argument is flipped for the second street.

LIBRARY ieee;
USE ieee.std_logic_1164.ALL;

ENTITY charLookup IS
  PORT( -- ports
    i_index : IN  STD_LOGIC_VECTOR(2 downto 0);  -- which of the six
    i_state : IN  STD_LOGIC_VECTOR(1 downto 0);  -- which phase
    i_invert: IN  STD_LOGIC;                     -- side street first
    o_char  : OUT STD_LOGIC_VECTOR(7 downto 0));
END charLookup;

ARCHITECTURE structural OF charLookup IS

  -- ascii, the two that are the same in every message
  CONSTANT chSP : STD_LOGIC_VECTOR(7 downto 0) := "00100000";  -- space
  CONSTANT chCR : STD_LOGIC_VECTOR(7 downto 0) := "00001101";  -- carriage return

  SIGNAL s1, s0, f, a, b, bBar  : STD_LOGIC;
  SIGNAL n0, n1, n2, n3, n4, n5 : STD_LOGIC;
  SIGNAL isLetter, isColour     : STD_LOGIC;
  SIGNAL letterChar, colourChar : STD_LOGIC_VECTOR(7 downto 0);

BEGIN
  s1 <= i_state(1);
  s0 <= i_state(0);

  -- one hot over the six slots
  n0 <= NOT i_index(2) AND NOT i_index(1) AND NOT i_index(0);
  n1 <= NOT i_index(2) AND NOT i_index(1) AND i_index(0);
  n2 <= NOT i_index(2) AND i_index(1) AND NOT i_index(0);
  n3 <= NOT i_index(2) AND i_index(1) AND i_index(0);
  n4 <= i_index(2) AND NOT i_index(1) AND NOT i_index(0);
  n5 <= i_index(2) AND NOT i_index(1) AND i_index(0);

  isLetter <= n0 OR n3;
  isColour <= n1 OR n4;

  -- M and S differ in four bits and nowhere else, so one bit picks between
  -- them. slot 3 wants the other street, and inverting wants the other street
  -- again, which is the same question twice.
  f <= i_invert XOR n3;

  letterChar(7) <= '0';
  letterChar(6) <= '1';
  letterChar(5) <= '0';
  letterChar(4) <= f;
  letterChar(3) <= NOT f;
  letterChar(2) <= NOT f;
  letterChar(1) <= f;
  letterChar(0) <= '1';

  -- the side street runs the same four phases as the main street with s1 the
  -- other way up, so one colour block does both. a is the first street and b
  -- flips it again for slot 4.
  a    <= s1 XOR i_invert;
  b    <= a XOR n4;
  bBar <= NOT b;

  -- g, y and r all start 011 and the five bits below that are one select each
  colourChar(7) <= '0';
  colourChar(6) <= '1';
  colourChar(5) <= '1';
  colourChar(4) <= b OR s0;
  colourChar(3) <= bBar AND s0;
  colourChar(2) <= bBar AND NOT s0;
  colourChar(1) <= b OR NOT s0;
  colourChar(0) <= bBar;

  -- four ways, not six. the top bit is zero in all seven characters.
  o_char(7) <= '0';
  o_char(6) <= (isLetter AND letterChar(6)) OR (isColour AND colourChar(6))
            OR (n2 AND chSP(6)) OR (n5 AND chCR(6));
  o_char(5) <= (isLetter AND letterChar(5)) OR (isColour AND colourChar(5))
            OR (n2 AND chSP(5)) OR (n5 AND chCR(5));
  o_char(4) <= (isLetter AND letterChar(4)) OR (isColour AND colourChar(4))
            OR (n2 AND chSP(4)) OR (n5 AND chCR(4));
  o_char(3) <= (isLetter AND letterChar(3)) OR (isColour AND colourChar(3))
            OR (n2 AND chSP(3)) OR (n5 AND chCR(3));
  o_char(2) <= (isLetter AND letterChar(2)) OR (isColour AND colourChar(2))
            OR (n2 AND chSP(2)) OR (n5 AND chCR(2));
  o_char(1) <= (isLetter AND letterChar(1)) OR (isColour AND colourChar(1))
            OR (n2 AND chSP(1)) OR (n5 AND chCR(1));
  o_char(0) <= (isLetter AND letterChar(0)) OR (isColour AND colourChar(0))
            OR (n2 AND chSP(0)) OR (n5 AND chCR(0));

END structural;
