LIBRARY IEEE;
USE IEEE.std_logic_1164.ALL;
USE IEEE.numeric_std.ALL;

ENTITY text_ram IS
    GENERIC (
        ADDR_WIDTH  : INTEGER := 13;                          -- 2**13 = 8192 >= 4800 cells
        INIT        : STD_LOGIC_VECTOR(7 DOWNTO 0) := x"20"
    );
    PORT (
        clk         : IN STD_LOGIC;

        we          : IN STD_LOGIC; -- Write enable
        write_addr  : IN STD_LOGIC_VECTOR(ADDR_WIDTH - 1 DOWNTO 0); -- Write address 1200 entries, 11 bits for address
        din         : IN STD_LOGIC_VECTOR(7 DOWNTO 0); -- Data input (8 bits)

        read_addr   : IN STD_LOGIC_VECTOR(ADDR_WIDTH - 1 DOWNTO 0); -- Read address
        dout        : OUT STD_LOGIC_VECTOR(7 DOWNTO 0) -- Data output
    );
END ENTITY text_ram;

ARCHITECTURE rtl OF text_ram IS
    TYPE ram_t IS ARRAY (0 TO 2 ** ADDR_WIDTH - 1) OF STD_LOGIC_VECTOR(7 DOWNTO 0); -- 1200 entries, each 8 bits
    SIGNAL ram: ram_t := (OTHERS => INIT); -- Initialize RAM with zeros
BEGIN

    PROCESS(clk)
    BEGIN
        IF rising_edge(clk) THEN
            IF we = '1' THEN
                ram(TO_INTEGER(UNSIGNED(write_addr))) <= din; -- Write data to RAM at specified address
            END IF;

            dout <= ram(TO_INTEGER(UNSIGNED(read_addr))); -- Read data from RAM at specified address
        END IF;
    END PROCESS;

END ARCHITECTURE rtl;
