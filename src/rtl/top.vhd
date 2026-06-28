LIBRARY IEEE;
USE IEEE.STD_LOGIC_1164.ALL;
USE IEEE.NUMERIC_STD.ALL;

ENTITY top IS
    PORT (
        clk    : IN STD_LOGIC;                       -- 100 MHz board clock
        reset  : IN STD_LOGIC;                       
        tx     : OUT STD_LOGIC;                       
        h_sync : OUT STD_LOGIC;
        v_sync : OUT STD_LOGIC;
        vga_r  : OUT STD_LOGIC_VECTOR(3 DOWNTO 0);
        vga_g  : OUT STD_LOGIC_VECTOR(3 DOWNTO 0);
        vga_b  : OUT STD_LOGIC_VECTOR(3 DOWNTO 0)
    );
END top;

ARCHITECTURE Behavioral OF top IS
    COMPONENT clk_wiz_0 IS
        PORT (
            clk_in1  : IN STD_LOGIC;
            clk_out1 : OUT STD_LOGIC;
            clk_out2 : OUT STD_LOGIC
        );
    END COMPONENT;

    SIGNAL core_clk  : STD_LOGIC;
    SIGNAL core_clki : STD_LOGIC;

    SIGNAL instr      : STD_LOGIC_VECTOR(31 DOWNTO 0);
    SIGNAL instr_addr : STD_LOGIC_VECTOR(31 DOWNTO 0);

    SIGNAL mem_we      : STD_LOGIC;
    SIGNAL vram_we     : STD_LOGIC;
    SIGNAL uart_we     : STD_LOGIC;
    SIGNAL led_we      : STD_LOGIC;
    SIGNAL byte_enable : STD_LOGIC_VECTOR(3 DOWNTO 0);

    SIGNAL mem_data_in  : STD_LOGIC_VECTOR(31 DOWNTO 0);
    SIGNAL mem_data_out : STD_LOGIC_VECTOR(31 DOWNTO 0);
    SIGNAL mem_addr     : STD_LOGIC_VECTOR(31 DOWNTO 0);

    CONSTANT COLUMNS : INTEGER := 80;                 -- 640 / 8 characters per row

    SIGNAL video_on  : STD_LOGIC;
    SIGNAL x_coord   : STD_LOGIC_VECTOR(9 DOWNTO 0);
    SIGNAL y_coord   : STD_LOGIC_VECTOR(9 DOWNTO 0);

    SIGNAL cell_addr : STD_LOGIC_VECTOR(12 DOWNTO 0); -- text cell -> RAM byte address
    SIGNAL vga_char  : STD_LOGIC_VECTOR(7 DOWNTO 0);  -- asynchronous byte out of the RAM
    SIGNAL char_code : STD_LOGIC_VECTOR(7 DOWNTO 0);  -- registered into the pixel domain

    SIGNAL font_col    : STD_LOGIC_VECTOR(2 DOWNTO 0); -- temp
    SIGNAL font_column : STD_LOGIC_VECTOR(2 DOWNTO 0);
    SIGNAL col_data    : STD_LOGIC_VECTOR(7 DOWNTO 0);

    SIGNAL row_d1, row    : STD_LOGIC_VECTOR(2 DOWNTO 0);
    SIGNAL video_on_d1, video_on_d2 : STD_LOGIC; -- temp
    SIGNAL pixel          : STD_LOGIC;
BEGIN

    clk_wiz_0_inst : clk_wiz_0
    PORT MAP(
        clk_in1  => clk,
        clk_out1 => core_clk,
        clk_out2 => core_clki
    );

    core_comp : ENTITY work.core
        PORT MAP(
            reset        => reset,
            clk          => core_clk,
            clki         => core_clki,
            instr        => instr,
            instr_addr   => instr_addr,
            mem_data_in  => mem_data_in,
            byte_enable  => byte_enable,
            mem_data_out => mem_data_out,
            mem_addr     => mem_addr
        );

    instr_rom_comp : ENTITY work.instr_rom
        PORT MAP(
            addr => instr_addr,
            rd   => instr
        );

    decoder_comp : ENTITY work.decoder
        PORT MAP(
            addr    => mem_addr,
            mem_we  => mem_we,
            vram_we => vram_we,
            uart_we => uart_we,
            led_we  => led_we
        );

    ram_comp : ENTITY work.ram
        PORT MAP(
            clk         => core_clk,
            we          => mem_we,
            byte_enable => byte_enable,
            addr        => mem_addr,
            din         => mem_data_out,
            dout        => mem_data_in
        );

    -- framebuffer CPU -> ASCII cells
    text_ram_comp : ENTITY work.text_ram
        PORT MAP(
            clk        => core_clk,
            we         => vram_we,
            write_addr => mem_addr(12 DOWNTO 0),
            din        => mem_data_out(7 DOWNTO 0),
            read_addr  => cell_addr,
            dout       => vga_char
        );


    -- reads characters 
    vga_sync_comp : ENTITY work.vga_sync
        PORT MAP(
            clk      => clk,
            reset    => reset,
            h_sync   => h_sync,
            v_sync   => v_sync,
            video_on => video_on,
            x_coord  => x_coord,
            y_coord  => y_coord
        );

    -- pixel -> RAM byte :  cell = (y/8)*80 + (x/8)
    cell_addr <= STD_LOGIC_VECTOR(resize(
                     unsigned(y_coord(9 DOWNTO 3)) * COLUMNS
                   + unsigned(x_coord(9 DOWNTO 3)), 13));
    font_col  <= x_coord(2 DOWNTO 0);

    PROCESS (clk)
    BEGIN
        IF rising_edge(clk) THEN
            char_code   <= vga_char;          -- sample the RAM byte into the pixel domain
            font_column <= font_col;          -- align column with char_code
            row_d1      <= y_coord(2 DOWNTO 0);
            row         <= row_d1;            -- align row with col_data
            video_on_d1 <= video_on;
            video_on_d2 <= video_on_d1;
        END IF;
    END PROCESS;

    font_rom_comp : ENTITY work.font_rom
        PORT MAP(
            clk       => clk,
            char_code => char_code,
            col       => font_column,
            col_data  => col_data
        );

    pixel <= col_data(to_integer(unsigned(row))) AND video_on_d2;

    vga_r <= (OTHERS => pixel);
    vga_g <= (OTHERS => pixel);
    vga_b <= (OTHERS => pixel);

    -- UART left disconnected for now
    tx <= '1';

END Behavioral;
