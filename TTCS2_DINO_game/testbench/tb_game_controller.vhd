library ieee;
use ieee.std_logic_1164.all;

entity tb_game_controller is
end entity;

architecture sim of tb_game_controller is

    constant CLK_PERIOD : time := 10 ns;

    signal clk         : std_logic := '0';
    signal reset       : std_logic := '0';
    signal start_pulse : std_logic := '0';
    signal collision   : std_logic := '0';
    signal game_state  : std_logic_vector(1 downto 0);
    signal game_enable : std_logic;

begin

    clk <= not clk after CLK_PERIOD / 2;

    dut : entity work.game_controller
        port map (
            clk         => clk,
            reset       => reset,
            start_pulse => start_pulse,
            collision   => collision,
            game_state  => game_state,
            game_enable => game_enable
        );

    stim_proc : process
    begin
        -- 1. Reset -> READY ("00"), game_enable = '0'
        reset <= '1';
        wait for 30 ns;
        assert game_state = "00" and game_enable = '0'
            report "ERROR: Expected READY state after reset" severity error;

        reset <= '0';
        wait for 20 ns;

        -- 2. Collision trong trang thai READY khong duoc chuyen trang thai
        collision <= '1';
        wait for 10 ns;
        collision <= '0';
        wait for 20 ns;
        assert game_state = "00"
            report "ERROR: Collision in READY should be ignored" severity error;

        -- 3. Nhan start_pulse -> READY -> PLAYING ("01"), game_enable = '1'
        start_pulse <= '1';
        wait for 10 ns;
        start_pulse <= '0';
        wait for 40 ns;
        assert game_state = "01" and game_enable = '1'
            report "ERROR: Expected PLAYING state after start_pulse" severity error;

        -- 4. Xay ra va cham -> PLAYING -> GAME_OVER ("10"), game_enable = '0'
        collision <= '1';
        wait for 10 ns;
        collision <= '0';
        wait for 40 ns;
        assert game_state = "10" and game_enable = '0'
            report "ERROR: Expected GAME_OVER state after collision" severity error;

        -- 5. Nhan start_pulse -> GAME_OVER -> PLAYING ("01")
        start_pulse <= '1';
        wait for 10 ns;
        start_pulse <= '0';
        wait for 30 ns;
        assert game_state = "01" and game_enable = '1'
            report "ERROR: Expected restart to PLAYING state" severity error;

        -- 6. Reset giua luc dang choi -> quay ve READY ("00")
        reset <= '1';
        wait for 20 ns;
        reset <= '0';
        wait for 20 ns;
        assert game_state = "00" and game_enable = '0'
            report "ERROR: Expected READY state after mid-game reset" severity error;

        report "TB_GAME_CONTROLLER PASSED" severity note;
        wait;
    end process;

end architecture;
