library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.tb_helpers_pkg.all;
use std.env.all;
entity monociclo_completo_tb is end entity;
architecture testbench of monociclo_completo_tb is
 signal clk : std_logic := '0';
 signal reset : std_logic := '1';
 signal pc, instr : std_logic_vector(31 downto 0);
 type words_t is array (1 to 55) of std_logic_vector(31 downto 0);
 constant expected_pc : words_t := (x"00000000", x"00000004", x"00000008", x"0000000C", x"00000010", x"00000014", x"00000018", x"0000001C", x"00000020", x"00000024", x"00000028", x"0000002C", x"00000030", x"00000034", x"00000038", x"0000003C", x"00000040", x"00000044", x"00000048", x"0000004C", x"00000050", x"00000054", x"00000058", x"0000005C", x"00000060", x"00000064", x"00000068", x"0000006C", x"00000070", x"00000074", x"00000078", x"0000007C", x"00000080", x"00000088", x"0000008C", x"00000090", x"00000098", x"0000009C", x"000000A0", x"000000A8", x"000000AC", x"000000B0", x"000000B8", x"000000BC", x"000000C0", x"000000C8", x"000000CC", x"000000D0", x"000000D8", x"000000DC", x"000000E0", x"000000E8", x"000000EC", x"000000F0", x"000000F4");
 constant expected_ir : words_t := (x"FF800093", x"00300113", x"00100193", x"002082B3", x"402082B3", x"0020F2B3", x"0020E2B3", x"0020C2B3", x"003112B3", x"0030D2B3", x"4030D2B3", x"0020A2B3", x"0020B2B3", x"0070F293", x"0030E293", x"FFF0C293", x"00209293", x"0020D293", x"4020D293", x"0000A293", x"0030B293", x"89ABD337", x"EEF30313", x"00602023", x"00002283", x"001000A3", x"00100283", x"00104283", x"00601123", x"00201283", x"00205283", x"00002283", x"00108463", x"00208463", x"06300393", x"00209463", x"00109463", x"06300393", x"0020C463", x"00114463", x"06300393", x"00115463", x"0020D463", x"06300393", x"00116463", x"0020E463", x"06300393", x"0020F463", x"00117463", x"06300393", x"0080046F", x"00040293", x"00700013", x"00000293", x"0000006F");
begin
 clk <= not clk after 25 ns;
 uut: entity work.monociclo port map(clk, reset, pc, instr);
 process begin
  wait until falling_edge(clk); reset <= '0';
  for i in 1 to 55 loop
   wait for 10 ns;
   assert_eq(pc, expected_pc(i), "PC ciclo " & integer'image(i));
   assert_eq(instr, expected_ir(i), "IR ciclo " & integer'image(i));
   report "Ciclo " & integer'image(i) & " | PC=0x" & to_hstring(pc) & " | IR=0x" & to_hstring(instr);
   wait until falling_edge(clk);
  end loop;
  report "=== Fin ==="; finish;
 end process;
end architecture;
