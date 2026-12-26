    
    library ieee;
    use ieee.std_logic_1164.all;
    use ieee.numeric_std.all;
    
    entity dino_top is
        port (
            CLK100 : in std_logic;
    
            btnC : in std_logic; -- Reset
            btnU : in std_logic; -- Jump
            btnL : in std_logic; -- Crouch
            btnD : in std_logic; -- Start / Restart
    
            vga_hsync : out std_logic;
            vga_vsync : out std_logic;
    
            vga_r : out std_logic_vector(3 downto 0);
            vga_g : out std_logic_vector(3 downto 0);
            vga_b : out std_logic_vector(3 downto 0)
        );
    end entity;
    
    architecture rtl of dino_top is
    
        -- Reset
        signal reset_i : std_logic;
    
        -- Input
        signal jump_p : std_logic;
        signal start_p : std_logic;
        signal crouch : std_logic;
        signal crouch_active : std_logic;
    
        -- VGA
        signal pixel_tick : std_logic;
        signal video_on : std_logic;
        signal hs : std_logic;
        signal vs : std_logic;
    
        signal pixel_x : unsigned(9 downto 0);
        signal pixel_y : unsigned(9 downto 0);
    
        -- Game timing
        signal frame_tick : std_logic := '0';
    
        -- Game controller
        signal game_state : std_logic_vector(1 downto 0);
        signal game_enable : std_logic;
    
        -- Dino
        signal dino_y : unsigned(9 downto 0);
    
        -- Obstacle
        signal obstacle_x : unsigned(9 downto 0);
        signal obstacle_type : std_logic_vector(1 downto 0);
        signal passed_pulse : std_logic;
    
        -- Collision
        signal collision : std_logic;
    
        -- Score
        signal score : unsigned(15 downto 0);
    
        -- Graphics
        signal pixel_on : std_logic;
    
    begin
    
        reset_i <= btnC;
    
        --------------------------------------------------
        -- VGA CONTROLLER
        --------------------------------------------------
        u_vga : entity work.vga_controller
            port map (
                clk        => CLK100,
                reset      => reset_i,
                pixel_tick => pixel_tick,
                pixel_x    => pixel_x,
                pixel_y    => pixel_y,
                hsync      => hs,
                vsync      => vs,
                video_on   => video_on
            );
    
        --------------------------------------------------
        -- INPUT CONTROLLER
        --------------------------------------------------
        u_input : entity work.input_controller
            port map (
                clk         => CLK100,
                reset       => reset_i,
                btn0        => btnU,
                btn1        => btnD,
                btn2        => btnL,
                jump_pulse  => jump_p,
                start_pulse => start_p,
                crouch      => crouch
            );
    
        --------------------------------------------------
        -- FRAME TICK
        --------------------------------------------------
        process(CLK100)
        begin
            if rising_edge(CLK100) then
    
                if reset_i = '1' then
                    frame_tick <= '0';
    
                else
                    frame_tick <= '0';
    
                    if pixel_tick = '1' and
                       pixel_x = 0 and
                       pixel_y = 0 then
    
                        frame_tick <= '1';
    
                    end if;
                end if;
    
            end if;
        end process;
    
        --------------------------------------------------
        -- GAME CONTROLLER
        --------------------------------------------------
        u_game : entity work.game_controller
            port map (
                clk         => CLK100,
                reset       => reset_i,
                start_pulse => start_p,
                collision   => collision,
                game_state  => game_state,
                game_enable => game_enable
            );
    
        --------------------------------------------------
        -- DINO CONTROLLER
        --------------------------------------------------
        u_dino : entity work.dino_controller
            port map (
                clk           => CLK100,
                reset         => reset_i,
                frame_tick    => frame_tick,
                game_enable   => game_enable,
                start_pulse   => start_p,
                jump_pulse    => jump_p,
                crouch        => crouch,
                dino_y        => dino_y,
                crouch_active => crouch_active
            );
    
        --------------------------------------------------
        -- OBSTACLE CONTROLLER
        --------------------------------------------------
        u_obstacle : entity work.obstacle_controller
            port map (
                clk           => CLK100,
                reset         => reset_i,
                frame_tick    => frame_tick,
                game_enable   => game_enable,
                start_pulse   => start_p,
                obstacle_x    => obstacle_x,
                obstacle_type => obstacle_type,
                passed_pulse  => passed_pulse
            );
    
        --------------------------------------------------
        -- COLLISION DETECTOR
        --------------------------------------------------
        u_collision : entity work.collision_detector
            port map (
                dino_y        => dino_y,
                crouch_active => crouch_active,
                obstacle_x    => obstacle_x,
                obstacle_type => obstacle_type,
                collision     => collision
            );
    
        --------------------------------------------------
        -- SCORE COUNTER
        --------------------------------------------------
        u_score : entity work.score_counter
            port map (
                clk          => CLK100,
                reset        => reset_i,
                game_enable  => game_enable,
                start_pulse  => start_p,
                passed_pulse => passed_pulse,
                score        => score
            );
    
        --------------------------------------------------
        -- GRAPHICS RENDERER
        --------------------------------------------------
        u_graphics : entity work.graphics_renderer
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
    
        --------------------------------------------------
        -- VGA OUTPUT
        --------------------------------------------------
        vga_hsync <= hs;
        vga_vsync <= vs;
    
        vga_r <= (others => pixel_on);
        vga_g <= (others => pixel_on);
        vga_b <= (others => pixel_on);
    
    end architecture;
