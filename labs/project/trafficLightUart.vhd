-- top entity for the project. the traffic light runs as it did in lab 3, the
-- message sender turns each phase change into six characters, and the uart
-- puts them on the serial line the usb cable already carries.
-- ports are table 4 of the handout, so they are the board pins.

LIBRARY ieee;
USE ieee.std_logic_1164.ALL;

ENTITY trafficLightUart IS
  PORT( -- ports
    GCLOCK    : IN  STD_LOGIC;                      -- E3, 100 MHz
    GRESETBAR : IN  STD_LOGIC;                      -- C12, CPU RESETN
    SSCS      : IN  STD_LOGIC;                      -- BTNC, the car sensor
    SW1       : IN  STD_LOGIC_VECTOR(3 downto 0);   -- main green time
    SW2       : IN  STD_LOGIC_VECTOR(3 downto 0);   -- side yellow time
    RXD       : IN  STD_LOGIC;                      -- C4, from the pc
    TXD       : OUT STD_LOGIC;                      -- D4, to the pc
    MSTL      : OUT STD_LOGIC_VECTOR(2 downto 0);   -- LD16
    SSTL      : OUT STD_LOGIC_VECTOR(2 downto 0);   -- LD17
    SEG       : OUT STD_LOGIC_VECTOR(6 downto 0);   -- cathodes, active low
    AN        : OUT STD_LOGIC_VECTOR(7 downto 0));  -- anodes, active low
END trafficLightUart;

ARCHITECTURE structural OF trafficLightUart IS

  COMPONENT trafficLightController IS
    PORT(
      CLOCK, RESETBAR, LOAD_FSM, CAPTEUR : IN STD_LOGIC;
      MSC_MAX, SSC_MAX : IN STD_LOGIC_VECTOR(3 downto 0);
      MSTL, SSTL : OUT STD_LOGIC_VECTOR(2 downto 0);
      SEG : OUT STD_LOGIC_VECTOR(6 downto 0);
      AN  : OUT STD_LOGIC_VECTOR(7 downto 0);
      STATE : OUT STD_LOGIC_VECTOR(1 downto 0));
  END COMPONENT;

  COMPONENT messageSender IS
    PORT(
      i_clock, i_resetBar, i_tdre, i_invert : IN STD_LOGIC;
      i_state : IN  STD_LOGIC_VECTOR(1 downto 0);
      o_char  : OUT STD_LOGIC_VECTOR(7 downto 0);
      o_write : OUT STD_LOGIC);
  END COMPONENT;

  COMPONENT uart IS
    PORT(
      i_clock, i_resetBar, i_write, i_rxd, i_read : IN STD_LOGIC;
      i_data : IN  STD_LOGIC_VECTOR(7 downto 0);
      o_tdre, o_txd : OUT STD_LOGIC;
      o_rdr  : OUT STD_LOGIC_VECTOR(7 downto 0);
      o_rdrf, o_fe, o_oe, o_received : OUT STD_LOGIC);
  END COMPONENT;

  COMPONENT dff IS
    PORT(
      i_resetBar, i_d, i_enable, i_clock : IN STD_LOGIC;
      o_q, o_qBar : OUT STD_LOGIC);
  END COMPONENT;

  SIGNAL state : STD_LOGIC_VECTOR(1 downto 0);
  SIGNAL char  : STD_LOGIC_VECTOR(7 downto 0);
  SIGNAL write, tdre, received, invert, invertNext : STD_LOGIC;

BEGIN

  -- lab 3 untouched except for the phase number coming out of it. the switch
  -- that used to hold the machine still is tied on here, so the light runs as
  -- soon as the board is programmed.
  light: trafficLightController PORT MAP(
    CLOCK    => GCLOCK,
    RESETBAR => GRESETBAR,
    LOAD_FSM => '1',
    MSC_MAX  => SW1,
    SSC_MAX  => SW2,
    CAPTEUR  => SSCS,
    MSTL     => MSTL,
    SSTL     => SSTL,
    SEG      => SEG,
    AN       => AN,
    STATE    => state
  );

  sender: messageSender PORT MAP(
    i_clock    => GCLOCK,
    i_resetBar => GRESETBAR,
    i_state    => state,
    i_tdre     => tdre,
    i_invert   => invert,
    o_char     => char,
    o_write    => write
  );

  -- rdr is acknowledged on the clock it fills, so the status bit never stands
  -- and an overrun cannot happen. the character itself is thrown away and
  -- only the fact that one arrived is used.
  theUart: uart PORT MAP(
    i_clock    => GCLOCK,
    i_resetBar => GRESETBAR,
    i_data     => char,
    i_write    => write,
    o_tdre     => tdre,
    i_rxd      => RXD,
    o_txd      => TXD,
    i_read     => received,
    o_rdr      => open,
    o_rdrf     => open,
    o_fe       => open,
    o_oe       => open,
    o_received => received
  );

  -- any character typed at the terminal flips the two streets round in the
  -- messages, which is the use the handout puts the receiver to
  invertNext <= NOT invert;

  invertReg: dff PORT MAP(
    i_resetBar => GRESETBAR,
    i_d        => invertNext,
    i_enable   => received,
    i_clock    => GCLOCK,
    o_q        => invert,
    o_qBar     => open
  );

END structural;
