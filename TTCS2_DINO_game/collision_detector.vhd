
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity collision_detector is
    port (
        dino_y        : in  unsigned(9 downto 0);
        crouch_active : in  std_logic;

        obstacle_x    : in  unsigned(9 downto 0);
        obstacle_type : in  std_logic_vector(1 downto 0);

        collision     : out std_logic
    );
end collision_detector;

architecture rtl of collision_detector is
begin

    process(dino_y, crouch_active, obstacle_x, obstacle_type)

        variable dy : integer;
        variable ox : integer;

        variable dino_height : integer;
        variable obs_width   : integer;
        variable obs_top     : integer;
        variable obs_bottom  : integer;

        variable hit_x : boolean;
        variable hit_y : boolean;

    begin

        dy := to_integer(dino_y);
        ox := to_integer(obstacle_x);

        if crouch_active = '1' then
            dino_height := 20;
        else
            dino_height := 40;
        end if;

        case obstacle_type is

            when "00" =>
                -- Xuong rong nho
                obs_width := 24;
                obs_top := 362;
                obs_bottom := 400;

            when "01" =>
                -- Xuong rong lon
                obs_width := 30;
                obs_top := 345;
                obs_bottom := 400;

            when "10" =>
                -- Hai xuong rong
                obs_width := 44;
                obs_top := 362;
                obs_bottom := 400;

            when others =>
                -- Chim bay
                obs_width := 32;
                obs_top := 350;
                obs_bottom := 366;

        end case;

        -- Kiem tra giao nhau theo truc X
        hit_x := (120 > ox) and
                 (80 < ox + obs_width);

        -- Kiem tra giao nhau theo truc Y
        hit_y := (dy + dino_height > obs_top) and
                 (dy < obs_bottom);

        if hit_x and hit_y then
            collision <= '1';
        else
            collision <= '0';
        end if;

    end process;

end rtl;
