LIBRARY IEEE;
USE IEEE.STD_LOGIC_1164.ALL;
USE IEEE.NUMERIC_STD.ALL;

ENTITY vga_sync IS
    PORT (
        clk         : IN STD_LOGIC;                      -- 100 MHz board clock
        reset       : IN STD_LOGIC;                      -- Optional but recommended button
        h_sync      : OUT STD_LOGIC;                     -- Horizontal Sync to VGA port
        v_sync      : OUT STD_LOGIC;                     -- Vertical Sync to VGA port
        video_on    : OUT STD_LOGIC;                     -- Video on signal to VGA port
        x_coord     : OUT STD_LOGIC_VECTOR(9 DOWNTO 0);  -- Current pixel x-coordinate (0 to 799)
        y_coord     : OUT STD_LOGIC_VECTOR(9 DOWNTO 0)   -- Current pixel y-coordinate (0 to 524)
    );
END vga_sync;

ARCHITECTURE behavioral OF vga_sync IS
    SIGNAL clk_div         : INTEGER RANGE 0 TO 3   := 0;
    SIGNAL pxl_tick        : STD_LOGIC              := '0';
    SIGNAL h_count         : INTEGER RANGE 0 TO 799 := 0;
    SIGNAL v_count         : INTEGER RANGE 0 TO 524 := 0;
BEGIN

    -- Find an IP for this
    PROCESS (clk)
    BEGIN
        IF rising_edge(clk) THEN
            IF clk_div = 3 THEN
                clk_div  <= 0;
                pxl_tick <= '1';
            ELSE
                clk_div  <= clk_div + 1;
                pxl_tick <= '0';
            END IF;
        END IF;
    END PROCESS;
    
    PROCESS (clk)
    BEGIN
        IF rising_edge(clk) THEN -- Make sure we are synchronized to the board's clock
            IF pxl_tick = '1' THEN  
                IF h_count = 799 THEN
                    h_count <= 0;
                    IF v_count = 524 THEN
                        v_count <= 0;
                    ELSE
                        v_count <= v_count + 1;
                    END IF;
                ELSE
                    h_count <= h_count + 1;
                END IF;
            END IF;
        END IF;
    END PROCESS;

    PROCESS (clk)
    BEGIN
        IF rising_edge(clk) THEN
            IF pxl_tick = '1' THEN -- Keep the value updates synchronized to the 25 MHz pixel grid
                IF h_count >= 656 AND h_count < 752 THEN
                    h_sync <= '0'; -- Active low during sync pulse
                ELSE
                    h_sync <= '1'; -- Idle high at all other times
                END IF;
            END IF;
        END IF;
    END PROCESS;

    PROCESS (clk)
    BEGIN
        IF rising_edge(clk) THEN
            IF pxl_tick = '1' THEN -- Keep the value updates synchronized to the 25 MHz pixel grid
                IF v_count >= 490 AND v_count < 492 THEN
                    v_sync <= '0'; -- Active low during sync pulse
                ELSE
                    v_sync <= '1'; -- Idle high at all other times
                END IF;
            END IF;
        END IF;
    END PROCESS;

    video_on <= '1' WHEN (h_count < 640 AND v_count < 480) ELSE '0';

    -- Output pixel coordinates
    x_coord  <= STD_LOGIC_VECTOR(to_unsigned(h_count, 10));
    y_coord  <= STD_LOGIC_VECTOR(to_unsigned(v_count, 10));

END behavioral;