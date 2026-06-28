LIBRARY IEEE;
USE IEEE.std_logic_1164.ALL;
USE IEEE.numeric_std.ALL;

-- Framebuffer for the text console
ENTITY text_ram IS
    GENERIC (
        ADDR_WIDTH : INTEGER := 13;                         -- 2**13 = 8192 >= 4800 cells
        INIT       : STD_LOGIC_VECTOR(7 DOWNTO 0) := x"20"  -- blank screen = spaces
    );
    PORT (
        clk        : IN  STD_LOGIC;                              

        we         : IN  STD_LOGIC;                             
        write_addr : IN  STD_LOGIC_VECTOR(ADDR_WIDTH - 1 DOWNTO 0);
        din        : IN  STD_LOGIC_VECTOR(7 DOWNTO 0);

        read_addr  : IN  STD_LOGIC_VECTOR(ADDR_WIDTH - 1 DOWNTO 0); -- cell index from VGA
        dout       : OUT STD_LOGIC_VECTOR(7 DOWNTO 0)               -- ASCII byte 
    );
END ENTITY text_ram;

ARCHITECTURE rtl OF text_ram IS
    TYPE ram_t IS ARRAY (0 TO 2 ** ADDR_WIDTH - 1) OF STD_LOGIC_VECTOR(7 DOWNTO 0);
    SIGNAL ram : ram_t := (OTHERS => INIT);
BEGIN

    -- Synchronous write port (CPU)
    PROCESS (clk)
    BEGIN
        IF rising_edge(clk) THEN
            IF we = '1' THEN
                ram(TO_INTEGER(UNSIGNED(write_addr))) <= din;
            END IF;
        END IF;
    END PROCESS;

    -- Asynchronous read port (VGA)
    dout <= ram(TO_INTEGER(UNSIGNED(read_addr)));

END ARCHITECTURE rtl;
