
--library ieee;
--use ieee.std_logic_1164.all;
--use ieee.numeric_std.all;

--entity dino_controller is
--    port (
--        clk           : in  std_logic;
--        reset         : in  std_logic;
--        frame_tick    : in  std_logic;
--        game_enable   : in  std_logic;
--        start_pulse   : in  std_logic;
--        jump_pulse    : in  std_logic;
--        crouch        : in  std_logic;

--        dino_y        : out unsigned(9 downto 0);
--        crouch_active : out std_logic
--    );
--end dino_controller;

--architecture rtl of dino_controller is

--    constant GROUND_Y    : integer := 360;
--    constant JUMP_HEIGHT : integer := 150;

--    signal jump_step : integer range 0 to 60 := 0;
--    signal jumping   : std_logic := '0';

--    signal y_pos : integer range 0 to 480 := GROUND_Y;

--    signal crouch_i : std_logic := '0';

--begin

--    process(clk)
--    begin
--        if rising_edge(clk) then

--            if reset = '1' then
--                jump_step <= 0;
--                jumping   <= '0';
--                y_pos     <= GROUND_Y;

--            elsif start_pulse = '1' then
--                jump_step <= 0;
--                jumping   <= '0';
--                y_pos     <= GROUND_Y;

--            elsif game_enable = '0' then
--                jump_step <= 0;
--                jumping   <= '0';
--                y_pos     <= GROUND_Y;

--            else

--                -- Bat dau nhay neu khong dang cui
--                if jump_pulse = '1' and
--                   jumping = '0' and
--                   crouch = '0' then

--                    jumping   <= '1';
--                    jump_step <= 0;
--                end if;

--                -- Cap nhat chuyen dong moi frame
--                if frame_tick = '1' and jumping = '1' then

--                    if jump_step = 60 then
--                        jumping   <= '0';
--                        jump_step <= 0;
--                        y_pos     <= GROUND_Y;

--                    else
--                        jump_step <= jump_step + 1;

--                        -- Giai doan bay len
--                        if jump_step < 30 then
--                            y_pos <= GROUND_Y -
--                                (jump_step + 1) * JUMP_HEIGHT / 30;

--                        -- Giai doan roi xuong
--                        else
--                            y_pos <= GROUND_Y -
--                                (60 - jump_step) * JUMP_HEIGHT / 30;
--                        end if;

--                    end if;
--                end if;

--            end if;
--        end if;
--    end process;

--    -- Chi cui khi dang choi va khong nhay
--    crouch_i <= '1' when
--                crouch = '1' and
--                jumping = '0' and
--                game_enable = '1'
--                else '0';

--    -- Dinh Dino ha xuong khi cui
--    dino_y <= to_unsigned(GROUND_Y + 20, 10)
--              when crouch_i = '1'
--              else to_unsigned(y_pos, 10);

--    crouch_active <= crouch_i;

--end rtl;

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity dino_controller is
    port (
        clk           : in  std_logic;
        reset         : in  std_logic;
        frame_tick    : in  std_logic;
        game_enable   : in  std_logic;
        start_pulse   : in  std_logic;
        jump_pulse    : in  std_logic;
        crouch        : in  std_logic;

        dino_y        : out unsigned(9 downto 0);
        crouch_active : out std_logic
    );
end dino_controller;

architecture rtl of dino_controller is

    constant GROUND_Y : integer := 360;

    signal jump_step : integer range 0 to 60 := 0;
    signal jumping   : std_logic := '0';

    -- Vi tri Dino khi nhay nam trong khoang 210 den 360
    signal y_pos : integer range 210 to 360 := GROUND_Y;

    signal crouch_i : std_logic := '0';

begin

    process(clk)
    begin
        if rising_edge(clk) then

            if reset = '1' then
                jump_step <= 0;
                jumping   <= '0';
                y_pos     <= GROUND_Y;

            elsif start_pulse = '1' then
                jump_step <= 0;
                jumping   <= '0';
                y_pos     <= GROUND_Y;

            elsif game_enable = '0' then
                jump_step <= 0;
                jumping   <= '0';
                y_pos     <= GROUND_Y;

            else

                -- Bat dau nhay neu khong dang cui
                if jump_pulse = '1' and
                   jumping = '0' and
                   crouch = '0' then

                    jumping   <= '1';
                    jump_step <= 0;
                end if;

                -- Cap nhat chuyen dong moi frame
                if frame_tick = '1' and jumping = '1' then

                    if jump_step = 60 then
                        jumping   <= '0';
                        jump_step <= 0;
                        y_pos     <= GROUND_Y;

                    else
                        jump_step <= jump_step + 1;

                        -- Giai doan bay len: moi frame tang 5 pixel
                        if jump_step < 30 then
                            y_pos <= y_pos - 5;

                        -- Dinh cua quy dao: giu nguyen 1 frame
                        elsif jump_step = 30 then
                            y_pos <= y_pos;

                        -- Giai doan roi xuong: moi frame giam do cao 5 pixel
                        else
                            y_pos <= y_pos + 5;
                        end if;

                    end if;
                end if;

            end if;
        end if;
    end process;

    -- Chi cui khi dang choi va khong nhay
    crouch_i <= '1' when
                crouch = '1' and
                jumping = '0' and
                game_enable = '1'
                else '0';

    -- Dinh Dino ha xuong khi cui
    dino_y <= to_unsigned(GROUND_Y + 20, 10)
              when crouch_i = '1'
              else to_unsigned(y_pos, 10);

    crouch_active <= crouch_i;

end rtl;
