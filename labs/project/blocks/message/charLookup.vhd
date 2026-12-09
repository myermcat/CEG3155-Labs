-- the message itself, built out of gates. there is no text stored anywhere in
-- the design, so the six bytes are made from the index and the phase.
-- four of the six are the same in every message. only slots 1 and 4 move, and
-- they are the two light colours, which is what the message says.

LIBRARY ieee;
USE ieee.std_logic_1164.ALL;

ENTITY charLookup IS
  PORT( -- ports
    i_index : IN  STD_LOGIC_VECTOR(2 downto 0);  -- which of the six
    i_state : IN  STD_LOGIC_VECTOR(1 downto 0);  -- which phase
    o_char  : OUT STD_LOGIC_VECTOR(7 downto 0));
END charLookup;

ARCHITECTURE structural OF charLookup IS

  -- ascii
  CONSTANT chM  : STD_LOGIC_VECTOR(7 downto 0) := "01001101";  -- M
  CONSTANT chSP : STD_LOGIC_VECTOR(7 downto 0) := "00100000";  -- space
  CONSTANT chS  : STD_LOGIC_VECTOR(7 downto 0) := "01010011";  -- S
  CONSTANT chCR : STD_LOGIC_VECTOR(7 downto 0) := "00001101";  -- carriage return
  CONSTANT chG  : STD_LOGIC_VECTOR(7 downto 0) := "01100111";  -- g
  CONSTANT chY  : STD_LOGIC_VECTOR(7 downto 0) := "01111001";  -- y
  CONSTANT chR  : STD_LOGIC_VECTOR(7 downto 0) := "01110010";  -- r

  SIGNAL s1, s0            : STD_LOGIC;
  SIGNAL selMG, selMY, selMR : STD_LOGIC;
  SIGNAL selSR, selSG, selSY : STD_LOGIC;
  SIGNAL n0, n1, n2, n3, n4, n5 : STD_LOGIC;
  SIGNAL mainChar, sideChar : STD_LOGIC_VECTOR(7 downto 0);

BEGIN
  s1 <= i_state(1);
  s0 <= i_state(0);

  -- s1 is the side street phase and s0 is a yellow phase, the same meaning the
  -- traffic light machine gives them
  selMG <= NOT s1 AND NOT s0;
  selMY <= NOT s1 AND s0;
  selMR <= s1;

  selSR <= NOT s1;
  selSG <= s1 AND NOT s0;
  selSY <= s1 AND s0;

  mainChar(7) <= (selMG AND chG(7)) OR (selMY AND chY(7)) OR (selMR AND chR(7));
  mainChar(6) <= (selMG AND chG(6)) OR (selMY AND chY(6)) OR (selMR AND chR(6));
  mainChar(5) <= (selMG AND chG(5)) OR (selMY AND chY(5)) OR (selMR AND chR(5));
  mainChar(4) <= (selMG AND chG(4)) OR (selMY AND chY(4)) OR (selMR AND chR(4));
  mainChar(3) <= (selMG AND chG(3)) OR (selMY AND chY(3)) OR (selMR AND chR(3));
  mainChar(2) <= (selMG AND chG(2)) OR (selMY AND chY(2)) OR (selMR AND chR(2));
  mainChar(1) <= (selMG AND chG(1)) OR (selMY AND chY(1)) OR (selMR AND chR(1));
  mainChar(0) <= (selMG AND chG(0)) OR (selMY AND chY(0)) OR (selMR AND chR(0));

  sideChar(7) <= (selSR AND chR(7)) OR (selSG AND chG(7)) OR (selSY AND chY(7));
  sideChar(6) <= (selSR AND chR(6)) OR (selSG AND chG(6)) OR (selSY AND chY(6));
  sideChar(5) <= (selSR AND chR(5)) OR (selSG AND chG(5)) OR (selSY AND chY(5));
  sideChar(4) <= (selSR AND chR(4)) OR (selSG AND chG(4)) OR (selSY AND chY(4));
  sideChar(3) <= (selSR AND chR(3)) OR (selSG AND chG(3)) OR (selSY AND chY(3));
  sideChar(2) <= (selSR AND chR(2)) OR (selSG AND chG(2)) OR (selSY AND chY(2));
  sideChar(1) <= (selSR AND chR(1)) OR (selSG AND chG(1)) OR (selSY AND chY(1));
  sideChar(0) <= (selSR AND chR(0)) OR (selSG AND chG(0)) OR (selSY AND chY(0));

  -- one hot over the six slots
  n0 <= NOT i_index(2) AND NOT i_index(1) AND NOT i_index(0);
  n1 <= NOT i_index(2) AND NOT i_index(1) AND i_index(0);
  n2 <= NOT i_index(2) AND i_index(1) AND NOT i_index(0);
  n3 <= NOT i_index(2) AND i_index(1) AND i_index(0);
  n4 <= i_index(2) AND NOT i_index(1) AND NOT i_index(0);
  n5 <= i_index(2) AND NOT i_index(1) AND i_index(0);

  o_char(7) <= (n0 AND chM(7)) OR (n1 AND mainChar(7)) OR (n2 AND chSP(7))
            OR (n3 AND chS(7)) OR (n4 AND sideChar(7)) OR (n5 AND chCR(7));
  o_char(6) <= (n0 AND chM(6)) OR (n1 AND mainChar(6)) OR (n2 AND chSP(6))
            OR (n3 AND chS(6)) OR (n4 AND sideChar(6)) OR (n5 AND chCR(6));
  o_char(5) <= (n0 AND chM(5)) OR (n1 AND mainChar(5)) OR (n2 AND chSP(5))
            OR (n3 AND chS(5)) OR (n4 AND sideChar(5)) OR (n5 AND chCR(5));
  o_char(4) <= (n0 AND chM(4)) OR (n1 AND mainChar(4)) OR (n2 AND chSP(4))
            OR (n3 AND chS(4)) OR (n4 AND sideChar(4)) OR (n5 AND chCR(4));
  o_char(3) <= (n0 AND chM(3)) OR (n1 AND mainChar(3)) OR (n2 AND chSP(3))
            OR (n3 AND chS(3)) OR (n4 AND sideChar(3)) OR (n5 AND chCR(3));
  o_char(2) <= (n0 AND chM(2)) OR (n1 AND mainChar(2)) OR (n2 AND chSP(2))
            OR (n3 AND chS(2)) OR (n4 AND sideChar(2)) OR (n5 AND chCR(2));
  o_char(1) <= (n0 AND chM(1)) OR (n1 AND mainChar(1)) OR (n2 AND chSP(1))
            OR (n3 AND chS(1)) OR (n4 AND sideChar(1)) OR (n5 AND chCR(1));
  o_char(0) <= (n0 AND chM(0)) OR (n1 AND mainChar(0)) OR (n2 AND chSP(0))
            OR (n3 AND chS(0)) OR (n4 AND sideChar(0)) OR (n5 AND chCR(0));

END structural;
