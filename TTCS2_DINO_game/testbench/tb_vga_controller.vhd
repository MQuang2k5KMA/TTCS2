library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_vga_controller is
end entity;

architecture sim of tb_vga_controller is

    constant CLK_PERIOD : time := 10 ns;

    signal clk        : std_logic := '0';
    signal reset      : std_logic := '0';
    signal pixel_tick : std_logic;
    signal frame_tick : std_logic;
    signal pixel_x    : unsigned(9 downto 0);
    signal pixel_y    : unsigned(9 downto 0);
    signal hsync      : std_logic;
    signal vsync      : std_logic;
    signal video_on   : std_logic;

    signal sim_done   : boolean := false;

begin

    clk <= not clk after CLK_PERIOD / 2 when not sim_done else '0';

    dut : entity work.vga_controller
        port map (
            clk        => clk,
            reset      => reset,
            pixel_tick => pixel_tick,
            frame_tick => frame_tick,
            pixel_x    => pixel_x,
            pixel_y    => pixel_y,
            hsync      => hsync,
            vsync      => vsync,
            video_on   => video_on
        );

    stim_proc : process
    begin
        -- 1. Kiem tra Reset
        reset <= '1';
        wait for 100 ns;
        assert pixel_x = to_unsigned(0, 10) and pixel_y = to_unsigned(0, 10)
            report "ERROR: pixel_x/y must be 0 during reset" severity error;

        reset <= '0';

        -- 2. Kiem tra vung hien thi ngang & HSYNC (dong dau tien)
        wait until pixel_x = to_unsigned(640, 10);
        wait for 1 ns;
        assert video_on = '0' report "ERROR: video_on must be 0 at pixel_x=640" severity error;

        wait until pixel_x = to_unsigned(656, 10);
        wait for 1 ns;
        assert hsync = '0' report "ERROR: hsync must go low at pixel_x=656" severity error;

        wait until pixel_x = to_unsigned(752, 10);
        wait for 1 ns;
        assert hsync = '1' report "ERROR: hsync must return high at pixel_x=752" severity error;

        -- 3. Kiem tra vung hien thi doc & VSYNC
        wait until pixel_y = to_unsigned(480, 10);
        wait for 1 ns;
        assert video_on = '0' report "ERROR: video_on must be 0 at pixel_y=480" severity error;

        wait until pixel_y = to_unsigned(490, 10);
        wait for 1 ns;
        assert vsync = '0' report "ERROR: vsync must go low at pixel_y=490" severity error;

        wait until pixel_y = to_unsigned(492, 10);
        wait for 1 ns;
        assert vsync = '1' report "ERROR: vsync must return high at pixel_y=492" severity error;

        -- 4. Cho den xung frame_tick o dau khung hinh moi (pixel_y=0, pixel_x=0)
        wait until frame_tick = '1';
        wait for 100 ns;

        report "TB_VGA_CONTROLLER PASSED" severity note;
        sim_done <= true;
        wait;
    end process;

end architecture;
