library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_score_counter is
end entity;

architecture sim of tb_score_counter is

    constant CLK_PERIOD : time := 10 ns;

    signal clk          : std_logic := '0';
    signal reset        : std_logic := '0';
    signal game_enable  : std_logic := '0';
    signal start_pulse  : std_logic := '0';
    signal passed_pulse : std_logic := '0';
    signal score        : unsigned(15 downto 0);

begin

    clk <= not clk after CLK_PERIOD / 2;

    dut : entity work.score_counter
        port map (
            clk          => clk,
            reset        => reset,
            game_enable  => game_enable,
            start_pulse  => start_pulse,
            passed_pulse => passed_pulse,
            score        => score
        );

    stim_proc : process
    begin
        -- 1. Reset -> score = 0
        reset <= '1';
        wait for 30 ns;
        assert to_integer(score) = 0 report "ERROR: score must be 0 on reset" severity error;

        reset <= '0';
        wait for 20 ns;

        -- 2. passed_pulse khi game_enable = '0' -> score van giu 0
        passed_pulse <= '1';
        wait for 10 ns;
        passed_pulse <= '0';
        wait for 20 ns;
        assert to_integer(score) = 0 report "ERROR: score must not increment when game_enable=0" severity error;

        -- 3. Bat game_enable = '1', gui 4 xung passed_pulse -> score tang tu 0 -> 4
        game_enable <= '1';
        for i in 1 to 4 loop
            wait until rising_edge(clk);
            passed_pulse <= '1';
            wait until rising_edge(clk);
            passed_pulse <= '0';
            wait for 20 ns;
        end loop;
        assert to_integer(score) = 4 report "ERROR: score should be 4" severity error;

        -- 4. Tat game_enable (Game Over) -> score giu nguyen gia tri 4
        game_enable <= '0';
        wait until rising_edge(clk);
        passed_pulse <= '1';
        wait until rising_edge(clk);
        passed_pulse <= '0';
        wait for 20 ns;
        assert to_integer(score) = 4 report "ERROR: score must hold on game_enable=0" severity error;

        -- 5. Nhan start_pulse -> xoa score ve 0, sau do tang len 1
        wait until rising_edge(clk);
        start_pulse <= '1';
        wait until rising_edge(clk);
        start_pulse <= '0';
        wait for 10 ns;
        assert to_integer(score) = 0 report "ERROR: start_pulse must clear score" severity error;

        game_enable <= '1';
        wait until rising_edge(clk);
        passed_pulse <= '1';
        wait until rising_edge(clk);
        passed_pulse <= '0';
        wait for 20 ns;
        assert to_integer(score) = 1 report "ERROR: score should be 1" severity error;

        report "TB_SCORE_COUNTER PASSED" severity note;
        wait;
    end process;

end architecture;
