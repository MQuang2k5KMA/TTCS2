library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_graphics_renderer is
end entity;

architecture sim of tb_graphics_renderer is

    signal pixel_x       : unsigned(9 downto 0) := (others => '0');
    signal pixel_y       : unsigned(9 downto 0) := (others => '0');
    signal video_on      : std_logic := '0';
    signal dino_y        : unsigned(9 downto 0) := to_unsigned(360, 10);
    signal crouch_active : std_logic := '0';
    signal obstacle_x    : unsigned(9 downto 0) := to_unsigned(200, 10);
    signal obstacle_type : std_logic_vector(1 downto 0) := "00";
    signal score         : unsigned(15 downto 0) := to_unsigned(1234, 16);
    signal game_state    : std_logic_vector(1 downto 0) := "01";
    signal pixel_on      : std_logic;

begin

    dut : entity work.graphics_renderer
        port map (
            pixel_x       => pixel_x,
            pixel_y       => pixel_y,
            video_on      => video_on,
            dino_y        => dino_y,
            crouch_active => crouch_active,
            obstacle_x    => obstacle_x,
            obstacle_type => obstacle_type,
            score         => score,
            game_state    => game_state,
            pixel_on      => pixel_on
        );

    stim_proc : process
    begin
        -- 1. video_on = '0' (ngoai vung hien thi) -> pixel_on phai bang '0' du dang o toa do mat dat
        video_on <= '0';
        pixel_x <= to_unsigned(100, 10);
        pixel_y <= to_unsigned(400, 10);
        wait for 20 ns;
        assert pixel_on = '0' report "Case 1 failed: video_on=0" severity error;

        -- 2. video_on = '1', nen trong (10, 100) -> pixel_on = '0'
        video_on <= '1';
        pixel_x <= to_unsigned(10, 10);
        pixel_y <= to_unsigned(100, 10);
        wait for 20 ns;
        assert pixel_on = '0' report "Case 2 failed: blank sky" severity error;

        -- 3. Ve duong mat dat tai y = 400 -> pixel_on = '1'
        pixel_x <= to_unsigned(10, 10);
        pixel_y <= to_unsigned(400, 10);
        wait for 20 ns;
        assert pixel_on = '1' report "Case 3 failed: ground line" severity error;

        -- 4. Ve Dino dung (x=90, y=370) -> pixel_on = '1'
        dino_y <= to_unsigned(360, 10);
        crouch_active <= '0';
        pixel_x <= to_unsigned(90, 10);
        pixel_y <= to_unsigned(370, 10);
        wait for 20 ns;
        assert pixel_on = '1' report "Case 4 failed: standing dino" severity error;

        -- 5. Dino cui (dino_y=380, crouch_active='1'): phan tren (90,370)='0', than cui (90,385)='1'
        dino_y <= to_unsigned(380, 10);
        crouch_active <= '1';
        pixel_x <= to_unsigned(90, 10);
        pixel_y <= to_unsigned(370, 10);
        wait for 20 ns;
        assert pixel_on = '0' report "Case 5a failed: upper crouch clear" severity error;

        pixel_y <= to_unsigned(385, 10);
        wait for 20 ns;
        assert pixel_on = '1' report "Case 5b failed: crouch body" severity error;

        -- 6. Ve cac loai chuong ngai vat tai obstacle_x = 200
        -- 6a. Xuong rong nho ("00") tai (210, 380)
        obstacle_type <= "00";
        pixel_x <= to_unsigned(210, 10);
        pixel_y <= to_unsigned(380, 10);
        wait for 20 ns;
        assert pixel_on = '1' report "Case 6a failed: small cactus" severity error;

        -- 6b. Xuong rong lon ("01") than chinh tai (215, 350)
        obstacle_type <= "01";
        pixel_x <= to_unsigned(215, 10);
        pixel_y <= to_unsigned(350, 10);
        wait for 20 ns;
        assert pixel_on = '1' report "Case 6b failed: large cactus" severity error;

        -- 6c. Hai xuong rong ("10") tai (230, 380)
        obstacle_type <= "10";
        pixel_x <= to_unsigned(230, 10);
        pixel_y <= to_unsigned(380, 10);
        wait for 20 ns;
        assert pixel_on = '1' report "Case 6c failed: double cactus" severity error;

        -- 6d. Chim bay ("11") tai (210, 358)
        obstacle_type <= "11";
        pixel_x <= to_unsigned(210, 10);
        pixel_y <= to_unsigned(358, 10);
        wait for 20 ns;
        assert pixel_on = '1' report "Case 6d failed: bird" severity error;

        -- 7. Ve diem so score = 1234: hang nghin='1' tai x=508 (local_x=2), y=24 (local_y=1) -> '1'
        score <= to_unsigned(1234, 16);
        pixel_x <= to_unsigned(508, 10);
        pixel_y <= to_unsigned(24, 10);
        wait for 20 ns;
        assert pixel_on = '1' report "Case 7a failed: score digit 1" severity error;

        -- An so 0 vo nghia khi score = 5 tai vi tri hang nghin (508, 24) -> '0'
        score <= to_unsigned(5, 16);
        wait for 20 ns;
        assert pixel_on = '0' report "Case 7b failed: leading zero suppression" severity error;

        -- 8. Chu "GAME OVER": khong hien khi game_state="01", hien khi game_state="10"
        game_state <= "01";
        pixel_x <= to_unsigned(170, 10); -- 'G', local_x=2
        pixel_y <= to_unsigned(220, 10); -- local_y=0
        wait for 20 ns;
        assert pixel_on = '0' report "Case 8a failed: GAME OVER hidden while playing" severity error;

        game_state <= "10";
        wait for 20 ns;
        assert pixel_on = '1' report "Case 8b failed: GAME OVER visible in state 10" severity error;

        report "TB_GRAPHICS_RENDERER PASSED" severity note;
        wait;
    end process;

end architecture;
