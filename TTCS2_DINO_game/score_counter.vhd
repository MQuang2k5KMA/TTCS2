
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity score_counter is
    port (
        clk          : in  std_logic;
        reset        : in  std_logic;
        game_enable  : in  std_logic;
        start_pulse  : in  std_logic;
        passed_pulse : in  std_logic;
        score        : out unsigned(15 downto 0)
    );
end score_counter;

architecture rtl of score_counter is

    signal score_reg : unsigned(15 downto 0) := (others => '0');

begin

    process(clk)
    begin
        if rising_edge(clk) then

            if reset = '1' then
                score_reg <= (others => '0');

            elsif start_pulse = '1' then
                score_reg <= (others => '0');

            elsif game_enable = '1' and passed_pulse = '1' then
                score_reg <= score_reg + 1;

            end if;

        end if;
    end process;

    score <= score_reg;

end rtl;
