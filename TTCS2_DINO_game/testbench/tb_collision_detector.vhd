library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_collision_detector is
end entity;

architecture sim of tb_collision_detector is

    signal dino_y        : unsigned(9 downto 0) := to_unsigned(360, 10);
    signal crouch_active : std_logic := '0';
    signal obstacle_x    : unsigned(9 downto 0) := to_unsigned(400, 10);
    signal obstacle_type : std_logic_vector(1 downto 0) := "00";
    signal collision     : std_logic;

begin

    dut : entity work.collision_detector
        port map (
            dino_y        => dino_y,
            crouch_active => crouch_active,
            obstacle_x    => obstacle_x,
            obstacle_type => obstacle_type,
            collision     => collision
        );

    stim_proc : process
    begin
        -- 1. Khong va cham: xuong rong nho ("00") o xa (x=400)
        dino_y <= to_unsigned(360, 10);
        crouch_active <= '0';
        obstacle_x <= to_unsigned(400, 10);
        obstacle_type <= "00";
        wait for 20 ns;
        assert collision = '0' report "Case 1 failed" severity error;

        -- 2. Va cham: xuong rong nho ("00", width=24) cham Dino (x=100)
        obstacle_x <= to_unsigned(100, 10);
        wait for 20 ns;
        assert collision = '1' report "Case 2 failed" severity error;

        -- 3. Nhay qua xuong rong lon ("01", top=345): dino_y = 280 -> khong va cham
        obstacle_type <= "01";
        dino_y <= to_unsigned(280, 10);
        wait for 20 ns;
        assert collision = '0' report "Case 3 failed" severity error;

        -- 4. Dino dung tren dat (dino_y=360) cham hai xuong rong ("10", width=44) tai x=60
        dino_y <= to_unsigned(360, 10);
        obstacle_type <= "10";
        obstacle_x <= to_unsigned(60, 10);
        wait for 20 ns;
        assert collision = '1' report "Case 4 failed" severity error;

        -- 5. Chim bay ("11", y=[350..366]) khi Dino dung (dino_y=360, y=[360..400]) -> va cham
        obstacle_type <= "11";
        obstacle_x <= to_unsigned(90, 10);
        dino_y <= to_unsigned(360, 10);
        crouch_active <= '0';
        wait for 20 ns;
        assert collision = '1' report "Case 5 failed" severity error;

        -- 6. Chim bay ("11") khi Dino cui (dino_y=380, crouch_active='1', y=[380..400]) -> ne thanh cong
        dino_y <= to_unsigned(380, 10);
        crouch_active <= '1';
        wait for 20 ns;
        assert collision = '0' report "Case 6 failed" severity error;

        -- 7. Kiem tra bien X: obstacle_x = 120 (khong giao nhau vi 120 > 120 la sai)
        dino_y <= to_unsigned(360, 10);
        crouch_active <= '0';
        obstacle_type <= "00";
        obstacle_x <= to_unsigned(120, 10);
        wait for 20 ns;
        assert collision = '0' report "Case 7 failed" severity error;

        -- 8. Vat can da vuot qua ben trai Dino (x=56, width=24 => 80 < 80 la sai)
        obstacle_x <= to_unsigned(56, 10);
        wait for 20 ns;
        assert collision = '0' report "Case 8 failed" severity error;

        report "TB_COLLISION_DETECTOR PASSED" severity note;
        wait;
    end process;

end architecture;
