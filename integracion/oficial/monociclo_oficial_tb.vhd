library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.tb_helpers_pkg.all;
use std.env.all;

entity monociclo_oficial_tb is end entity;
architecture testbench of monociclo_oficial_tb is
    constant CLK_PERIOD : time := 50 ns;
    signal clk : std_logic := '0';
    signal reset : std_logic := '1';
    signal pc, instr : std_logic_vector(31 downto 0);
    type words_t is array (1 to 14) of std_logic_vector(31 downto 0);
    constant expected_pc : words_t := (x"00000000", x"00000004", x"00000008", x"0000000C", x"00000010", x"00000014", x"0000001C", x"00000024", x"00000028", x"00000028", x"00000028", x"00000028", x"00000028", x"00000028");
    constant expected_ir : words_t := (x"00A00093", x"01400113", x"002081B3", x"00302023", x"00002203", x"00418463", x"0080036F", x"12345437", x"0000006F", x"0000006F", x"0000006F", x"0000006F", x"0000006F", x"0000006F");
begin
    clk <= not clk after CLK_PERIOD / 2;
    uut: entity work.monociclo port map(clk => clk, reset => reset, dbg_pc => pc, dbg_instr => instr);
    process
    begin
        wait until falling_edge(clk);
        reset <= '0';
        for i in 1 to 14 loop
            wait for 10 ns;
            assert_eq(pc, expected_pc(i), "PC ciclo " & integer'image(i));
            assert_eq(instr, expected_ir(i), "IR ciclo " & integer'image(i));
            report "Ciclo " & integer'image(i) & " | PC=0x" & to_hstring(pc) & " | IR=0x" & to_hstring(instr);
            wait until falling_edge(clk);
        end loop;
        report "MONOCICLO: TODAS LAS PRUEBAS CORRECTAS";
        finish;
    end process;
end architecture;
