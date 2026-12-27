
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity obstacle_controller is
    port (
        clk           : in  std_logic;
        reset         : in  std_logic;
        frame_tick    : in  std_logic;
        game_enable   : in  std_logic;
        start_pulse   : in  std_logic;

        obstacle_x    : out unsigned(9 downto 0);
        obstacle_type : out std_logic_vector(1 downto 0);
        passed_pulse  : out std_logic
    );
end obstacle_controller;

architecture rtl of obstacle_controller is

    constant DINO_X : integer := 80;

    signal x_pos : integer range -80 to 900 := 640;

    signal obs_type : std_logic_vector(1 downto 0) := "00";

    signal passed   : std_logic := '0';
    signal passed_i : std_logic := '0';

    signal lfsr : std_logic_vector(7 downto 0) := "10110101";

    -- 600 frame = 10 giay neu VGA chay 60 frame/s
    signal elapsed_frames : integer range 0 to 2400 := 0;

    signal speed : integer range 3 to 6 := 3;

    function obstacle_width(t : std_logic_vector(1 downto 0))
        return integer is
    begin
        case t is
            when "00" => return 24;
            when "01" => return 30;
            when "10" => return 44;
            when others => return 32;
        end case;
    end function;

begin

    process(clk)
        variable feedback  : std_logic;
        variable next_lfsr : std_logic_vector(7 downto 0);
        variable new_type  : std_logic_vector(1 downto 0);
        variable new_gap   : integer;
    begin
        if rising_edge(clk) then

            -- Xoa xung passed sau moi chu ky clock
            passed_i <= '0';

            if reset = '1' then

                x_pos <= 640;
                obs_type <= "00";
                passed <= '0';

                lfsr <= "10110101";
                elapsed_frames <= 0;
                speed <= 3;

            elsif start_pulse = '1' then

                x_pos <= 640;
                obs_type <= "00";
                passed <= '0';

                lfsr <= "10110101";
                elapsed_frames <= 0;
                speed <= 3;

            elsif frame_tick = '1' and game_enable = '1' then

                -- Dem thoi gian choi
                if elapsed_frames < 2400 then
                    elapsed_frames <= elapsed_frames + 1;
                end if;

                -- Tang toc do moi 10 giay
                if elapsed_frames >= 1800 then
                    speed <= 6;
                elsif elapsed_frames >= 1200 then
                    speed <= 5;
                elsif elapsed_frames >= 600 then
                    speed <= 4;
                else
                    speed <= 3;
                end if;

                -- Di chuyen vat can
                x_pos <= x_pos - speed;

                -- Vat can da ra khoi man hinh
                if x_pos <= -obstacle_width(obs_type) then

                    -- Cap nhat LFSR
                    feedback := lfsr(7) xor lfsr(5) xor
                                lfsr(4) xor lfsr(3);

                    next_lfsr := lfsr(6 downto 0) & feedback;
                    lfsr <= next_lfsr;

                    -- Chon loai vat can
                    new_type := next_lfsr(1 downto 0);
                    obs_type <= new_type;

                    -- Tao khoang cach giua cac vat can
                    new_gap := to_integer(unsigned(next_lfsr(4 downto 2))) * 8;

                    x_pos <= 640 + new_gap;
                    passed <= '0';

                -- Kiem tra Dino da vuot vat can
                elsif x_pos + obstacle_width(obs_type) < DINO_X
                      and passed = '0' then

                    passed <= '1';
                    passed_i <= '1';

                end if;

            end if;
        end if;
    end process;

    -- Gioi han gia tri dau ra unsigned
   process(x_pos)
begin
    if x_pos < 0 then
        obstacle_x <= (others => '0');
    else
        obstacle_x <= to_unsigned(x_pos, 10);
    end if;
end process;

    obstacle_type <= obs_type;
    passed_pulse <= passed_i;

end rtl;
