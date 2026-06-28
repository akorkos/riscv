LIBRARY ieee;
USE ieee.std_logic_1164.ALL;
USE ieee.numeric_std.ALL;

ENTITY rx_top IS
    GENERIC (
        counter_max  : unsigned(15 DOWNTO 0) := to_unsigned(25, 16);
        cycles_valid : INTEGER               := 6
    );
    PORT (
        clk     : IN STD_LOGIC;
        cpu_clk : IN STD_LOGIC;
        rx      : IN STD_LOGIC;

        data_out   : OUT STD_LOGIC_VECTOR(7 DOWNTO 0);
        data_valid : OUT STD_LOGIC := '0'
    );
END rx_top;

ARCHITECTURE Behavioral OF rx_top IS
    COMPONENT fifo_generator_1 IS
        PORT (
            wr_clk : IN STD_LOGIC;
            rd_clk : IN STD_LOGIC;
            wr_en  : IN STD_LOGIC;
            din    : IN STD_LOGIC_VECTOR(7 DOWNTO 0);
            rd_en  : IN STD_LOGIC;
            dout   : OUT STD_LOGIC_VECTOR(7 DOWNTO 0);
            empty  : OUT STD_LOGIC
        );
    END COMPONENT;
    SIGNAL wr_en          : STD_LOGIC := '0';
    SIGNAL rd_en          : STD_LOGIC := '0';
    SIGNAL fifo_empty     : STD_LOGIC;
    SIGNAL data_valid_d   : STD_LOGIC                    := '0';
    SIGNAL counter        : unsigned(15 DOWNTO 0)        := (OTHERS => '0');
    SIGNAL rx_buffer      : STD_LOGIC_VECTOR(1 DOWNTO 0) := "11";
    SIGNAL message        : STD_LOGIC_VECTOR(7 DOWNTO 0) := (OTHERS => '0');
    SIGNAL cycles_counter : unsigned(5 DOWNTO 0)         := (OTHERS => '0');

    SIGNAL err    : STD_LOGIC := '0';
    SIGNAL parity : STD_LOGIC := '0';
    SIGNAL d_bit  : INTEGER   := 0;

    TYPE state_type IS (IDLE, START, DATA, P, STOP);
    TYPE pixel_pos_type IS (RG, B);
    SIGNAL state : state_type := IDLE;
BEGIN
    fifo_generator_1_inst : fifo_generator_1
    PORT MAP(
        wr_clk => clk,
        rd_clk => cpu_clk,
        wr_en  => wr_en,
        din    => message,
        rd_en  => rd_en,
        dout   => data_out,
        empty  => fifo_empty
    );

    PROCESS (clk)
    BEGIN

        IF rising_edge(clk) THEN
            wr_en <= '0';

            rx_buffer <= rx_buffer(0) & rx;
            IF state = IDLE AND rx_buffer = "10" THEN
                counter <= to_unsigned(434, 16); -- counter = counter_max / 2
                state   <= START;
            ELSIF counter < counter_max THEN
                counter <= counter + 1;
            ELSE
                counter <= (OTHERS => '0');
                CASE state IS
                    WHEN IDLE =>

                    WHEN START =>
                        parity <= '0';
                        d_bit  <= 0;
                        state  <= DATA;
                    WHEN DATA =>
                        IF d_bit = 7 THEN
                            state <= P;
                        END IF;
                        message <= rx & message(7 DOWNTO 1);
                        parity  <= parity XOR rx;
                        d_bit   <= d_bit + 1;
                    WHEN P =>
                        IF rx /= parity THEN
                            err <= '1';
                        END IF;
                        state <= STOP;
                        wr_en <= '1';
                    WHEN STOP =>
                        state <= IDLE;
                    WHEN OTHERS =>
                        state <= IDLE;
                END CASE;
            END IF;
        END IF;
    END PROCESS;

    PROCESS (cpu_clk)
    BEGIN
        IF rising_edge(cpu_clk) THEN
            rd_en <= '0';

            IF cycles_counter < cycles_valid THEN
                cycles_counter <= cycles_counter + 1;
            ELSE
                IF fifo_empty = '0' THEN
                    cycles_counter <= (OTHERS => '0');
                    data_valid_d   <= '1';
                    rd_en          <= '1';
                ELSE
                    data_valid_d <= '0';
                END IF;
            END IF;
            data_valid <= data_valid_d;

        END IF;
    END PROCESS;
END Behavioral;