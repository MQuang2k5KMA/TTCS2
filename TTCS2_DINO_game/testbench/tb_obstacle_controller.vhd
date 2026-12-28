library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_obstacle_controller is
end entity;

architecture sim of tb_obstacle_controller is

    constant CLK_PERIOD : time := 10 ns;

    signal clk           : std_logic := '0';
    signal reset         : std_logic := '0';
    signal frame_tick    : std_logic := '0';
    signal game_enable   : std_logic := '0';
    signal start_pulse   : std_logic := '0';
    signal obstacle_x    : unsigned(9 downto 0);
    signal obstacle_type : std_logic_vector(1 downto 0);
    signal passed_pulse  : std_logic;

    signal sim_done      : boolean := false;
    signal pass_count    : integer := 0;

begin

    clk <= not clk after CLK_PERIOD / 2 when not sim_done else '0';

    dut : entity work.obstacle_controller
        port map (
            clk           => clk,
            reset         => reset,
            frame_tick    => frame_tick,
            game_enable   => game_enable,
            start_pulse   => start_pulse,
            obstacle_x    => obstacle_x,
            obstacle_type => obstacle_type,
            passed_pulse  => passed_pulse
        );

    -- Tao frame_tick moi 2 chu ky clock (20 ns) de mo phong nhieu chu ky xuat hien vat can va tang toc
    frame_gen : process
    begin
        while not sim_done loop
            wait until rising_edge(clk);
            frame_tick <= '1';
            wait until rising_edge(clk);
            frame_tick <= '0';
        end loop;
        wait;
    end process;

    -- Dem so lan vuot vat can thanh cong
    count_proc : process(clk)
    begin
        if rising_edge(clk) then
            if passed_pulse = '1' then
                pass_count <= pass_count + 1;
            end if;
        end if;
    end process;

    stim_proc : process
    begin
        -- 1. Reset -> obstacle_x = 640, obstacle_type = "00"
        reset <= '1';
        wait for 30 ns;
        assert to_integer(obstacle_x) = 640 and obstacle_type = "00"
            report "ERROR: Initial obstacle_x should be 640 and type 00" severity error;

        reset <= '0';
        game_enable <= '1';

        -- 2. Chay 680 frame (~13.6 us) de quan sat:
        --    - Vat can 1 di chuyen tu 640 ve 0, kich hoat passed_pulse khi vuot qua Dino (X=80)
        --    - Respawn vat can moi voi LFSR (obstacle_type thay doi, obstacle_x = 640 + gap)
        --    - Vat can 2, 3 di chuyen va tang toc do sau frame 600
        wait for 13600 ns;

        assert pass_count >= 2
            report "ERROR: Expected at least 2 passed_pulse events" severity error;

        -- 3. Kiem tra start_pulse reset lai vi tri vat can ve 640
        wait until rising_edge(clk);
        start_pulse <= '1';
        wait until rising_edge(clk);
        start_pulse <= '0';
        wait for 1 ns;
        assert to_integer(obstacle_x) = 640 and obstacle_type = "00"
            report "ERROR: start_pulse should reset obstacle to x=640, type=00" severity error;
        wait for 40 ns;

        report "TB_OBSTACLE_CONTROLLER PASSED" severity note;
        sim_done <= true;
        wait;
    end process;

end architecture;
