library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_dino_controller is
end entity;

architecture sim of tb_dino_controller is

    constant CLK_PERIOD : time := 10 ns;

    signal clk           : std_logic := '0';
    signal reset         : std_logic := '0';
    signal frame_tick    : std_logic := '0';
    signal game_enable   : std_logic := '0';
    signal start_pulse   : std_logic := '0';
    signal jump_pulse    : std_logic := '0';
    signal crouch        : std_logic := '0';
    signal dino_y        : unsigned(9 downto 0);
    signal crouch_active : std_logic;

    signal sim_done      : boolean := false;

begin

    clk <= not clk after CLK_PERIOD / 2 when not sim_done else '0';

    dut : entity work.dino_controller
        port map (
            clk           => clk,
            reset         => reset,
            frame_tick    => frame_tick,
            game_enable   => game_enable,
            start_pulse   => start_pulse,
            jump_pulse    => jump_pulse,
            crouch        => crouch,
            dino_y        => dino_y,
            crouch_active => crouch_active
        );

    -- Tao frame_tick nhanh (1 xung moi 4 chu ky clock = 40 ns) de mo phong tron 1 cu nhay 60 frame
    frame_gen : process
    begin
        while not sim_done loop
            wait until rising_edge(clk);
            frame_tick <= '1';
            wait until rising_edge(clk);
            frame_tick <= '0';
            wait until rising_edge(clk);
            wait until rising_edge(clk);
        end loop;
        wait;
    end process;

    stim_proc : process
    begin
        -- 1. Reset -> dino_y = 360, crouch_active = '0'
        reset <= '1';
        wait for 40 ns;
        assert to_integer(dino_y) = 360 and crouch_active = '0'
            report "ERROR: Initial dino_y should be 360" severity error;

        reset <= '0';
        game_enable <= '1';
        wait for 40 ns;

        -- 2. Kich hoat nhay (jump_pulse = '1' trong 1 chu ky)
        wait until rising_edge(clk);
        jump_pulse <= '1';
        wait until rising_edge(clk);
        jump_pulse <= '0';

        -- 3. Cho Dino bay len dinh (30 frame * 40 ns = 1200 ns)
        wait for 1240 ns;
        assert to_integer(dino_y) = 210
            report "ERROR: Peak jump height should reach dino_y = 210" severity error;

        -- Thu nhan cui khi dang o tren khong -> khong duoc cui khi dang nhay
        crouch <= '1';
        wait for 80 ns;
        assert crouch_active = '0'
            report "ERROR: Dino cannot crouch while jumping" severity error;
        crouch <= '0';

        -- 4. Cho Dino roi xuong mat dat (con ~31 frame)
        wait for 1320 ns;
        assert to_integer(dino_y) = 360
            report "ERROR: Dino should land back at y = 360" severity error;

        -- 5. Kiem tra cui khi dang dung tren mat dat -> dino_y = 380, crouch_active = '1'
        crouch <= '1';
        wait for 40 ns;
        assert crouch_active = '1' and to_integer(dino_y) = 380
            report "ERROR: Crouching Dino should have dino_y = 380" severity error;

        -- Thu nhay trong luc dang cui -> khong duoc phep nhay
        wait until rising_edge(clk);
        jump_pulse <= '1';
        wait until rising_edge(clk);
        jump_pulse <= '0';
        wait for 120 ns;
        assert to_integer(dino_y) = 380
            report "ERROR: Dino should not jump while crouching" severity error;

        -- Nha nut cui -> tro ve 360
        crouch <= '0';
        wait for 80 ns;
        assert to_integer(dino_y) = 360 and crouch_active = '0'
            report "ERROR: Dino should return to y = 360 after releasing crouch" severity error;

        report "TB_DINO_CONTROLLER PASSED" severity note;
        sim_done <= true;
        wait;
    end process;

end architecture;
