
library ieee;
use ieee.std_logic_1164.all;

entity input_controller is
    port (
        clk          : in  std_logic;
        reset        : in  std_logic;

        btn0         : in  std_logic; -- Jump
        btn1         : in  std_logic; -- Start
        btn2         : in  std_logic; -- Crouch

        jump_pulse   : out std_logic;
        start_pulse  : out std_logic;
        crouch       : out std_logic
    );
end input_controller;

architecture rtl of input_controller is

    signal btn0_sync1, btn0_sync2 : std_logic := '0';
    signal btn1_sync1, btn1_sync2 : std_logic := '0';
    signal btn2_sync1, btn2_sync2 : std_logic := '0';

    signal btn0_prev : std_logic := '0';
    signal btn1_prev : std_logic := '0';

begin

    process(clk)
    begin
        if rising_edge(clk) then
            if reset = '1' then

                btn0_sync1 <= '0';
                btn0_sync2 <= '0';
                btn1_sync1 <= '0';
                btn1_sync2 <= '0';
                btn2_sync1 <= '0';
                btn2_sync2 <= '0';

                btn0_prev <= '0';
                btn1_prev <= '0';

                jump_pulse  <= '0';
                start_pulse <= '0';
                crouch      <= '0';

            else

                -- Dong bo nut nhan
                btn0_sync1 <= btn0;
                btn0_sync2 <= btn0_sync1;

                btn1_sync1 <= btn1;
                btn1_sync2 <= btn1_sync1;

                btn2_sync1 <= btn2;
                btn2_sync2 <= btn2_sync1;

                -- Mac dinh xung bang 0
                jump_pulse  <= '0';
                start_pulse <= '0';

                -- Phat hien canh len nut Jump
                if btn0_sync2 = '1' and btn0_prev = '0' then
                    jump_pulse <= '1';
                end if;

                -- Phat hien canh len nut Start
                if btn1_sync2 = '1' and btn1_prev = '0' then
                    start_pulse <= '1';
                end if;

                -- Giu nut de cui
                crouch <= btn2_sync2;

                btn0_prev <= btn0_sync2;
                btn1_prev <= btn1_sync2;

            end if;
        end if;
    end process;

end rtl;
