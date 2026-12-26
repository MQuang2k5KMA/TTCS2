
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity vga_controller is
    port (
        clk        : in  std_logic;
        reset      : in  std_logic;

        pixel_tick : out std_logic;
        frame_tick : out std_logic;

        pixel_x    : out unsigned(9 downto 0);
        pixel_y    : out unsigned(9 downto 0);

        hsync      : out std_logic;
        vsync      : out std_logic;
        video_on   : out std_logic
    );
end vga_controller;

architecture rtl of vga_controller is

    -- VGA 640x480, pixel clock 25 MHz
    constant H_VISIBLE : integer := 640;
    constant H_FRONT   : integer := 16;
    constant H_SYNC    : integer := 96;
    constant H_BACK    : integer := 48;
    constant H_TOTAL   : integer := 800;

    constant V_VISIBLE : integer := 480;
    constant V_FRONT   : integer := 10;
    constant V_SYNC    : integer := 2;
    constant V_BACK    : integer := 33;
    constant V_TOTAL   : integer := 525;

    signal div_count : integer range 0 to 3 := 0;
    signal h_count   : integer range 0 to H_TOTAL-1 := 0;
    signal v_count   : integer range 0 to V_TOTAL-1 := 0;

    signal pix_en    : std_logic := '0';

begin

    -- Chia clock 100 MHz thanh pixel enable 25 MHz
    process(clk)
    begin
        if rising_edge(clk) then
            if reset = '1' then
                div_count <= 0;
                pix_en <= '0';
            else
                if div_count = 3 then
                    div_count <= 0;
                    pix_en <= '1';
                else
                    div_count <= div_count + 1;
                    pix_en <= '0';
                end if;
            end if;
        end if;
    end process;

    -- Bo dem toa do pixel
    process(clk)
    begin
        if rising_edge(clk) then
            if reset = '1' then
                h_count <= 0;
                v_count <= 0;

            elsif pix_en = '1' then
                if h_count = H_TOTAL-1 then
                    h_count <= 0;

                    if v_count = V_TOTAL-1 then
                        v_count <= 0;
                    else
                        v_count <= v_count + 1;
                    end if;

                else
                    h_count <= h_count + 1;
                end if;
            end if;
        end if;
    end process;

    -- Xung cho phep cap nhat pixel
    pixel_tick <= pix_en;

    -- Xung bao bat dau khung hinh moi
    frame_tick <= '1' when
                  (reset = '0' and
                   pix_en = '1' and
                   h_count = 0 and
                   v_count = 0)
                  else '0';

    -- Vung hien thi
    video_on <= '1' when
                (h_count < H_VISIBLE and
                 v_count < V_VISIBLE)
                else '0';

    -- HSYNC, VSYNC tich cuc muc thap
    hsync <= '0' when
             (h_count >= H_VISIBLE + H_FRONT and
              h_count < H_VISIBLE + H_FRONT + H_SYNC)
             else '1';

    vsync <= '0' when
             (v_count >= V_VISIBLE + V_FRONT and
              v_count < V_VISIBLE + V_FRONT + V_SYNC)
             else '1';

    -- Xuat toa do pixel
    pixel_x <= to_unsigned(h_count, 10);
    pixel_y <= to_unsigned(v_count, 10);

end rtl;
