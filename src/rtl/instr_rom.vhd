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
    -- copy the "hello world\n" from RAM
    -- into the framebuffer at 0x01000000, advancing a
    -- cursor and wrapping at 80 columns
    CONSTANT rom : instr_rom_type := (
        x"01000337",   -- 0:  lui  t1, 0x01000     ; t1 = framebuffer base 0x01000000
        x"00000293",   -- 1:  addi t0, x0, 0       ; t0 = cursor = 0
        x"00000e93",   -- 2:  addi t4, x0, 0       ; t4 = column = 0
        x"1b000593",   -- 3:  addi a1, x0, 432     ; a1 = string pointer
        -- loop:
        x"0005c503",   -- 4:  lbu  a0, 0(a1)       ; a0 = *ptr
        x"04050263",   -- 5:  beq  a0, x0, done    ; stop at null terminator
        x"00158593",   -- 6:  addi a1, a1, 1       ; ptr++
        x"00a00393",   -- 7:  addi t2, x0, 10      ; t2 = '\n'
        x"02750263",   -- 8:  beq  a0, t2, newline
        x"00530e33",   -- 9:  add  t3, t1, t0      ; t3 = base + cursor
        x"00ae0023",   -- 10: sb   a0, 0(t3)       ; framebuffer[cursor] = char
        x"00128293",   -- 11: addi t0, t0, 1       ; cursor++
        x"001e8e93",   -- 12: addi t4, t4, 1       ; column++
        x"05000f13",   -- 13: addi t5, x0, 80      ; t5 = 80
        x"fdee9ce3",   -- 14: bne  t4, t5, loop    ; not end of line -> continue
        x"00000e93",   -- 15: addi t4, x0, 0       ; wrap column
        x"fd1ff06f",   -- 16: j    loop
        -- newline:
        x"05000f13",   -- 17: addi t5, x0, 80      ; t5 = 80
        x"41df0fb3",   -- 18: sub  t6, t5, t4      ; t6 = 80 - column
        x"01f282b3",   -- 19: add  t0, t0, t6      ; cursor -> next line start
        x"00000e93",   -- 20: addi t4, x0, 0       ; column = 0
        x"fbdff06f",   -- 21: j    loop
        -- done:
        x"0000006f",   -- 22: j    done            ; halt
        OTHERS => (OTHERS => '0')
    );
BEGIN
    rd <= rom(to_integer(unsigned(addr(10 DOWNTO 2))));
END Behavioral;