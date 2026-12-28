library ieee;
use ieee.std_logic_1164.all;

entity tb_input_controller is
end entity;

architecture sim of tb_input_controller is

    constant CLK_PERIOD : time := 10 ns;

    signal clk         : std_logic := '0';
    signal reset       : std_logic := '0';
    signal btn0        : std_logic := '0'; -- Jump
    signal btn1        : std_logic := '0'; -- Start
    signal btn2        : std_logic := '0'; -- Crouch
    signal jump_pulse  : std_logic;
    signal start_pulse : std_logic;
    signal crouch      : std_logic;

begin

    -- Clock 100 MHz
    clk <= not clk after CLK_PERIOD / 2;

    dut : entity work.input_controller
        port map (
            clk         => clk,
            reset       => reset,
            btn0        => btn0,
            btn1        => btn1,
            btn2        => btn2,
            jump_pulse  => jump_pulse,
            start_pulse => start_pulse,
            crouch      => crouch
        );

    stim_proc : process
    begin
        -- 1. Reset he thong
        reset <= '1';
        btn0  <= '0';
        btn1  <= '0';
        btn2  <= '0';
        wait for 40 ns;

        assert jump_pulse = '0' and start_pulse = '0' and crouch = '0'
            report "ERROR: Outputs must be 0 during reset"
            severity error;

        reset <= '0';
        wait for 30 ns;

        -- 2. Nhan nut Start (btn1) -> tao 1 xung start_pulse
        btn1 <= '1';
        wait for 60 ns;
        btn1 <= '0';
        wait for 40 ns;

        -- 3. Nhan nut Jump (btn0) -> tao 1 xung jump_pulse
        btn0 <= '1';
        wait for 60 ns;
        btn0 <= '0';
        wait for 40 ns;

        -- 4. Giu nut Crouch (btn2) -> crouch len 1 theo muc nhan
        btn2 <= '1';
        wait for 80 ns;
        assert crouch = '1'
            report "ERROR: crouch must be 1 while btn2 is held"
            severity error;

        -- 5. Nhan Jump trong luc dang giu Crouch
        btn0 <= '1';
        wait for 50 ns;
        btn0 <= '0';
        btn2 <= '0';
        wait for 50 ns;

        -- 6. Kiem tra Reset giua chung
        btn1 <= '1';
        wait for 10 ns;
        reset <= '1';
        wait for 30 ns;
        assert jump_pulse = '0' and start_pulse = '0' and crouch = '0'
            report "ERROR: Outputs must clear on reset"
            severity error;

        report "TB_INPUT_CONTROLLER PASSED" severity note;
        wait;
    end process;

end architecture;
