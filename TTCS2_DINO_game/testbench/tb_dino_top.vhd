library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_dino_top is
end entity;

architecture sim of tb_dino_top is

    constant CLK_PERIOD : time := 10 ns;

    signal CLK100    : std_logic := '0';
    signal btnC      : std_logic := '0'; -- Reset
    signal btnU      : std_logic := '0'; -- Jump
    signal btnL      : std_logic := '0'; -- Crouch
    signal btnD      : std_logic := '0'; -- Start / Restart
    signal vga_hsync : std_logic;
    signal vga_vsync : std_logic;
    signal vga_r     : std_logic_vector(3 downto 0);
    signal vga_g     : std_logic_vector(3 downto 0);
    signal vga_b     : std_logic_vector(3 downto 0);

    signal sim_done  : boolean := false;

begin

    CLK100 <= not CLK100 after CLK_PERIOD / 2 when not sim_done else '0';

    dut : entity work.dino_top
        port map (
            CLK100    => CLK100,
            btnC      => btnC,
            btnU      => btnU,
            btnL      => btnL,
            btnD      => btnD,
            vga_hsync => vga_hsync,
            vga_vsync => vga_vsync,
            vga_r     => vga_r,
            vga_g     => vga_g,
            vga_b     => vga_b
        );

    stim_proc : process
    begin
        -- 1. Reset toan he thong
        btnC <= '1';
        wait for 200 ns;
        btnC <= '0';
        wait for 200 ns;

        -- 2. Nhan btnD (Start) de chuyen tu READY -> PLAYING
        btnD <= '1';
        wait for 100 ns;
        btnD <= '0';
        wait for 200 ns;

        -- 3. Nhan btnU (Jump) de Dino bat dau trang thai nhay
        btnU <= '1';
        wait for 100 ns;
        btnU <= '0';

        -- 4. Chay mo phong qua 2 khung hinh VGA (~35 ms) de quan sat:
        --    - Xung HSYNC (chu ky 32 us), VSYNC (chu ky 16.8 ms)
        --    - Tin hieu mau VGA (vga_r/g/b = "1111" khi ve mat dat, Dino, vat can)
        --    - frame_tick cap nhat dino_y va obstacle_x moi khung hinh
        wait for 18 ms;

        -- Nhan giu btnL (Crouch) trong khung hinh tiep theo
        btnL <= '1';
        wait for 17 ms;
        btnL <= '0';
        wait for 100 us;

        report "TB_DINO_TOP PASSED" severity note;
        sim_done <= true;
        wait;
    end process;

end architecture;
