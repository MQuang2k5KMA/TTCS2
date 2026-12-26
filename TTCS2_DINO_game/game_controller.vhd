
library ieee;
use ieee.std_logic_1164.all;

entity game_controller is
    port (
        clk          : in  std_logic;
        reset        : in  std_logic;

        start_pulse  : in  std_logic;
        collision    : in  std_logic;

        game_state  : out std_logic_vector(1 downto 0);
        game_enable : out std_logic
    );
end game_controller;

architecture rtl of game_controller is

    constant READY     : std_logic_vector(1 downto 0) := "00";
    constant PLAYING   : std_logic_vector(1 downto 0) := "01";
    constant GAME_OVER : std_logic_vector(1 downto 0) := "10";

    signal state : std_logic_vector(1 downto 0) := READY;

begin

    process(clk)
    begin
        if rising_edge(clk) then
            if reset = '1' then
                state <= READY;

            else
                case state is

                    when READY =>
                        if start_pulse = '1' then
                            state <= PLAYING;
                        end if;

                    when PLAYING =>
                        if collision = '1' then
                            state <= GAME_OVER;
                        end if;

                    when GAME_OVER =>
                        if start_pulse = '1' then
                            state <= PLAYING;
                        end if;

                    when others =>
                        state <= READY;

                end case;
            end if;
        end if;
    end process;

    game_state <= state;

    game_enable <= '1' when state = PLAYING
                  else '0';

end rtl;
