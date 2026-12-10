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

  -- TODO

BEGIN

END structural;
