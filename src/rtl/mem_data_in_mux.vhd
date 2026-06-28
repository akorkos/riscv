LIBRARY IEEE;
USE IEEE.STD_LOGIC_1164.ALL;

ENTITY mem_data_in_mux IS
    PORT (
        addr      : IN STD_LOGIC_VECTOR (31 DOWNTO 0);
        ram_data  : IN STD_LOGIC_VECTOR (31 DOWNTO 0);
        uart_data : IN STD_LOGIC_VECTOR (31 DOWNTO 0);
        mem_data  : OUT STD_LOGIC_VECTOR (31 DOWNTO 0));
END mem_data_in_mux;

ARCHITECTURE Behavioral OF mem_data_in_mux IS

BEGIN
    PROCESS (ALL)
    BEGIN
        IF addr = x"02000100" THEN
            mem_data <= uart_data;
        ELSIF addr = x"02000101" THEN
            mem_data <= x"00" & uart_data(31 DOWNTO 8);
        ELSIF addr = x"02000102" THEN
            mem_data <= x"0000" & uart_data(31 DOWNTO 16);
        ELSIF addr = x"02000103" THEN
            mem_data <= x"000000" & uart_data(31 DOWNTO 24);
        ELSE
            mem_data <= ram_data;
        END IF;
    END PROCESS;
END Behavioral;