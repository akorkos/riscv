LIBRARY IEEE;
USE IEEE.STD_LOGIC_1164.ALL;
USE IEEE.NUMERIC_STD.ALL;

ENTITY instr_rom IS
    PORT (
        addr : IN STD_LOGIC_VECTOR (31 DOWNTO 0);
        rd   : OUT STD_LOGIC_VECTOR (31 DOWNTO 0)
    );
END instr_rom;

ARCHITECTURE Behavioral OF instr_rom IS
    TYPE instr_rom_type IS ARRAY(0 TO 128) OF STD_LOGIC_VECTOR(31 DOWNTO 0);
    CONSTANT rom : instr_rom_type := (
        x"020002b7", --lui t0, 0x2000
        x"10028293", --	addi	t0,t0,256 # 0x2000100
        x"00000313", --	addi	t1,zero,0
        x"00000013", --	addi	zero,zero,0
        x"00000013", --	addi	zero,zero,0
        x"00000013", --	addi	zero,zero,0
        x"0002a503", --	lw	a0,0(t0)
        x"01855593", --	srli	a1,a0,0x18
        x"00328583", --	lb	a1,3(t0)
        x"fe0584e3", --	beq	a1,zero,0xc
        x"00a30023", --	sb	a0,0(t1)
        x"00130313", --	addi	t1,t1,1
        x"fe9ff06f", --	jal	zero,0x18
        OTHERS => (OTHERS => '0')
    );
BEGIN
    rd <= rom(to_integer(unsigned(addr(10 DOWNTO 2))));
END Behavioral;