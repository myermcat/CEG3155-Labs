-- sweeps every index, phase and invert combination through the lookup

LIBRARY ieee;
USE ieee.std_logic_1164.ALL;

ENTITY charLookup_tb IS
END charLookup_tb;

ARCHITECTURE sim OF charLookup_tb IS

  COMPONENT charLookup IS
    PORT (
      i_index  : IN  STD_LOGIC_VECTOR(2 downto 0);
      i_state  : IN  STD_LOGIC_VECTOR(1 downto 0);
      i_invert : IN  STD_LOGIC;
      o_char   : OUT STD_LOGIC_VECTOR(7 downto 0));
  END COMPONENT;

  SIGNAL index  : STD_LOGIC_VECTOR(2 downto 0) := "000";
  SIGNAL state  : STD_LOGIC_VECTOR(1 downto 0) := "00";
  SIGNAL invert : STD_LOGIC := '0';
  SIGNAL ch     : STD_LOGIC_VECTOR(7 downto 0);

BEGIN

  dut : charLookup port map (
    i_index => index, i_state => state, i_invert => invert, o_char => ch);

  -- 2 inverts by 4 phases by 6 characters, one every 10 ns
  sweep : PROCESS
  BEGIN
    FOR f IN 0 TO 1 LOOP
      IF f = 0 THEN invert <= '0'; ELSE invert <= '1'; END IF;
      FOR s IN 0 TO 3 LOOP
        CASE s IS
          WHEN 0 => state <= "00";
          WHEN 1 => state <= "01";
          WHEN 2 => state <= "10";
          WHEN OTHERS => state <= "11";
        END CASE;
        FOR n IN 0 TO 5 LOOP
          CASE n IS
            WHEN 0 => index <= "000";
            WHEN 1 => index <= "001";
            WHEN 2 => index <= "010";
            WHEN 3 => index <= "011";
            WHEN 4 => index <= "100";
            WHEN OTHERS => index <= "101";
          END CASE;
          WAIT FOR 10 ns;
        END LOOP;
      END LOOP;
    END LOOP;
    WAIT;
  END PROCESS;

END sim;
