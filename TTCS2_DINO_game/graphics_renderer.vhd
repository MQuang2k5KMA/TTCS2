
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity graphics_renderer is
    port (
        pixel_x       : in  unsigned(9 downto 0);
        pixel_y       : in  unsigned(9 downto 0);
        video_on      : in  std_logic;

        dino_y        : in  unsigned(9 downto 0);
        crouch_active : in  std_logic;

        obstacle_x    : in  unsigned(9 downto 0);
        obstacle_type : in  std_logic_vector(1 downto 0);

        score         : in  unsigned(15 downto 0);
        game_state    : in  std_logic_vector(1 downto 0);

        pixel_on      : out std_logic
    );
end graphics_renderer;

architecture rtl of graphics_renderer is

    constant DINO_X      : integer := 80;
    constant DINO_WIDTH  : integer := 40;
    constant GROUND_Y    : integer := 400;

    -- Font 5x7
    function font_row(c : character; r : integer)
        return std_logic_vector is
    begin
        case c is

            when '0' =>
                case r is
                    when 0 => return "01110";
                    when 1 => return "10001";
                    when 2 => return "10011";
                    when 3 => return "10101";
                    when 4 => return "11001";
                    when 5 => return "10001";
                    when 6 => return "01110";
                    when others => return "00000";
                end case;

            when '1' =>
                case r is
                    when 0 => return "00100";
                    when 1 => return "01100";
                    when 2 => return "00100";
                    when 3 => return "00100";
                    when 4 => return "00100";
                    when 5 => return "00100";
                    when 6 => return "01110";
                    when others => return "00000";
                end case;

            when '2' =>
                case r is
                    when 0 => return "01110";
                    when 1 => return "10001";
                    when 2 => return "00001";
                    when 3 => return "00010";
                    when 4 => return "00100";
                    when 5 => return "01000";
                    when 6 => return "11111";
                    when others => return "00000";
                end case;

            when '3' =>
                case r is
                    when 0 => return "11110";
                    when 1 => return "00001";
                    when 2 => return "00001";
                    when 3 => return "01110";
                    when 4 => return "00001";
                    when 5 => return "00001";
                    when 6 => return "11110";
                    when others => return "00000";
                end case;

            when '4' =>
                case r is
                    when 0 => return "00010";
                    when 1 => return "00110";
                    when 2 => return "01010";
                    when 3 => return "10010";
                    when 4 => return "11111";
                    when 5 => return "00010";
                    when 6 => return "00010";
                    when others => return "00000";
                end case;

            when '5' =>
                case r is
                    when 0 => return "11111";
                    when 1 => return "10000";
                    when 2 => return "10000";
                    when 3 => return "11110";
                    when 4 => return "00001";
                    when 5 => return "00001";
                    when 6 => return "11110";
                    when others => return "00000";
                end case;

            when '6' =>
                case r is
                    when 0 => return "01110";
                    when 1 => return "10000";
                    when 2 => return "10000";
                    when 3 => return "11110";
                    when 4 => return "10001";
                    when 5 => return "10001";
                    when 6 => return "01110";
                    when others => return "00000";
                end case;

            when '7' =>
                case r is
                    when 0 => return "11111";
                    when 1 => return "00001";
                    when 2 => return "00010";
                    when 3 => return "00100";
                    when 4 => return "01000";
                    when 5 => return "01000";
                    when 6 => return "01000";
                    when others => return "00000";
                end case;

            when '8' =>
                case r is
                    when 0 => return "01110";
                    when 1 => return "10001";
                    when 2 => return "10001";
                    when 3 => return "01110";
                    when 4 => return "10001";
                    when 5 => return "10001";
                    when 6 => return "01110";
                    when others => return "00000";
                end case;

            when '9' =>
                case r is
                    when 0 => return "01110";
                    when 1 => return "10001";
                    when 2 => return "10001";
                    when 3 => return "01111";
                    when 4 => return "00001";
                    when 5 => return "00001";
                    when 6 => return "01110";
                    when others => return "00000";
                end case;

            when 'G' =>
                case r is
                    when 0 => return "01110";
                    when 1 => return "10001";
                    when 2 => return "10000";
                    when 3 => return "10111";
                    when 4 => return "10001";
                    when 5 => return "10001";
                    when 6 => return "01110";
                    when others => return "00000";
                end case;

            when 'A' =>
                case r is
                    when 0 => return "01110";
                    when 1 => return "10001";
                    when 2 => return "10001";
                    when 3 => return "11111";
                    when 4 => return "10001";
                    when 5 => return "10001";
                    when 6 => return "10001";
                    when others => return "00000";
                end case;

            when 'M' =>
                case r is
                    when 0 => return "10001";
                    when 1 => return "11011";
                    when 2 => return "10101";
                    when 3 => return "10101";
                    when 4 => return "10001";
                    when 5 => return "10001";
                    when 6 => return "10001";
                    when others => return "00000";
                end case;

            when 'E' =>
                case r is
                    when 0 => return "11111";
                    when 1 => return "10000";
                    when 2 => return "10000";
                    when 3 => return "11110";
                    when 4 => return "10000";
                    when 5 => return "10000";
                    when 6 => return "11111";
                    when others => return "00000";
                end case;

            when 'O' =>
                case r is
                    when 0 => return "01110";
                    when 1 => return "10001";
                    when 2 => return "10001";
                    when 3 => return "10001";
                    when 4 => return "10001";
                    when 5 => return "10001";
                    when 6 => return "01110";
                    when others => return "00000";
                end case;

            when 'V' =>
                case r is
                    when 0 => return "10001";
                    when 1 => return "10001";
                    when 2 => return "10001";
                    when 3 => return "10001";
                    when 4 => return "10001";
                    when 5 => return "01010";
                    when 6 => return "00100";
                    when others => return "00000";
                end case;

            when 'R' =>
                case r is
                    when 0 => return "11110";
                    when 1 => return "10001";
                    when 2 => return "10001";
                    when 3 => return "11110";
                    when 4 => return "10100";
                    when 5 => return "10010";
                    when 6 => return "10001";
                    when others => return "00000";
                end case;

            when others =>
                return "00000";

        end case;
    end function;

begin

    process(pixel_x, pixel_y, video_on,
            dino_y, crouch_active,
            obstacle_x, obstacle_type,
            score, game_state)

        variable x : integer;
        variable y : integer;
        variable dy : integer;
        variable ox : integer;
        variable sc : integer;

        variable dino_height : integer;

        variable draw_pixel : std_logic;

        variable digit_value  : integer;
        variable digit_index  : integer;
        variable digit_char   : character;
        variable leading_zero : boolean;

        variable char_index : integer;
        variable char_value : character;
        variable local_x : integer;
        variable local_y : integer;
        variable glyph : std_logic_vector(4 downto 0);

    begin

        x  := to_integer(pixel_x);
        y  := to_integer(pixel_y);
        dy := to_integer(dino_y);
        ox := to_integer(obstacle_x);
        sc := to_integer(score);

        draw_pixel := '0';

        if video_on = '1' then

            ------------------------------------------------
            -- MAT DAT
            ------------------------------------------------
            if y = GROUND_Y then
                draw_pixel := '1';
            end if;

            ------------------------------------------------
            -- DINO
            ------------------------------------------------
            if crouch_active = '1' then
                dino_height := 20;
            else
                dino_height := 40;
            end if;

            if x >= DINO_X and
               x < DINO_X + DINO_WIDTH and
               y >= dy and
               y < dy + dino_height then

                draw_pixel := '1';
            end if;

            ------------------------------------------------
            -- CHUONG NGAI VAT
            ------------------------------------------------
            case obstacle_type is

                when "00" =>
                    -- Xuong rong nho
                    if x >= ox and x < ox + 24 and
                       y >= 362 and y < 400 then
                        draw_pixel := '1';
                    end if;

                when "01" =>
                    -- Xuong rong lon, than va hai nhanh
                    if (x >= ox + 10 and x < ox + 20 and
                        y >= 345 and y < 400) or

                       (x >= ox and x < ox + 12 and
                        y >= 360 and y < 374) or

                       (x >= ox + 18 and x < ox + 30 and
                        y >= 355 and y < 369) then

                        draw_pixel := '1';
                    end if;

                when "10" =>
                    -- Hai xuong rong
                    if (x >= ox and x < ox + 16 and
                        y >= 362 and y < 400) or

                       (x >= ox + 24 and x < ox + 44 and
                        y >= 362 and y < 400) then

                        draw_pixel := '1';
                    end if;

                when others =>
                    -- Chim bay
                    if (x >= ox + 4 and x < ox + 28 and
                        y >= 355 and y < 361) or

                       (x >= ox and x < ox + 12 and
                        y >= 350 and y < 356) or

                       (x >= ox + 20 and x < ox + 32 and
                        y >= 350 and y < 356) then

                        draw_pixel := '1';
                    end if;

            end case;

            ------------------------------------------------
            -- HIEN THI DIEM SO
            ------------------------------------------------
            if x >= 500 and x < 596 and
               y >= 20 and y < 48 then

                digit_index := (x - 500) / 24;
                local_x := ((x - 500) mod 24) / 4;
                local_y := (y - 20) / 4;

                case digit_index is
                    when 0 =>
                        digit_value := (sc / 1000) mod 10;
                    when 1 =>
                        digit_value := (sc / 100) mod 10;
                    when 2 =>
                        digit_value := (sc / 10) mod 10;
                    when others =>
                        digit_value := sc mod 10;
                end case;

                leading_zero := false;

                if digit_index = 0 and digit_value = 0 then
                    leading_zero := true;

                elsif digit_index = 1 and
                      (sc / 1000) = 0 and digit_value = 0 then
                    leading_zero := true;

                elsif digit_index = 2 and
                      (sc / 100) = 0 and digit_value = 0 then
                    leading_zero := true;
                end if;

                case digit_value is
                    when 0 => digit_char := '0';
                    when 1 => digit_char := '1';
                    when 2 => digit_char := '2';
                    when 3 => digit_char := '3';
                    when 4 => digit_char := '4';
                    when 5 => digit_char := '5';
                    when 6 => digit_char := '6';
                    when 7 => digit_char := '7';
                    when 8 => digit_char := '8';
                    when others => digit_char := '9';
                end case;

                glyph := font_row(digit_char, local_y);

                if not leading_zero then
                    if glyph(4 - local_x) = '1' then
                        draw_pixel := '1';
                    end if;
                end if;

            end if;

            ------------------------------------------------
            -- GAME OVER
            ------------------------------------------------
            if game_state = "10" then

                if x >= 158 and x < 482 and
                   y >= 219 and y < 261 then

                    char_index := (x - 158) / 36;
                    local_x := ((x - 158) mod 36) / 6;
                    local_y := (y - 219) / 6;

                    case char_index is
                        when 0 => char_value := 'G';
                        when 1 => char_value := 'A';
                        when 2 => char_value := 'M';
                        when 3 => char_value := 'E';
                        when 4 => char_value := ' ';
                        when 5 => char_value := 'O';
                        when 6 => char_value := 'V';
                        when 7 => char_value := 'E';
                        when others => char_value := 'R';
                    end case;

                    glyph := font_row(char_value, local_y);

                    if glyph(4 - local_x) = '1' then
                        draw_pixel := '1';
                    end if;

                end if;

            end if;

        end if;

        pixel_on <= draw_pixel;

    end process;

end rtl;
