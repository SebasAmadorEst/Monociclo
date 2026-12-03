library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use work.tb_helpers_pkg.all;
use IEEE.NUMERIC_STD.ALL;

entity DM_tb is end entity;
architecture testbench of DM_tb is
    signal Address, DataWr, DataRd : std_logic_vector(31 downto 0) := (others => '0');
    signal DMWr : std_logic := '0';
    signal DMCtrl : std_logic_vector(2 downto 0) := "000";
begin
    uut: entity work.DM port map(Address, DataWr, DMWr, DMCtrl, DataRd);
    process
        procedure store(a : natural; c : std_logic_vector(2 downto 0); d : std_logic_vector(31 downto 0)) is
        begin
            Address <= std_logic_vector(to_unsigned(a,32)); DMCtrl <= c;
            DataWr <= d; DMWr <= '1'; wait for 10 ns;
            assert_eq(DataRd, x"00000000", "DM escritura");
        end procedure;
        procedure load(a : natural; c : std_logic_vector(2 downto 0); expected : std_logic_vector(31 downto 0)) is
        begin
            Address <= std_logic_vector(to_unsigned(a,32)); DMCtrl <= c;
            DMWr <= '0'; wait for 10 ns;
            assert_eq(DataRd, expected, "ERROR DM: esperado ");
        end procedure;
    begin
        load(0,"010",x"00000000");
        store(0,"010",x"DEADBEEF");
        load(0,"010",x"DEADBEEF");
        load(0,"000",x"FFFFFFEF");
        load(0,"100",x"000000EF");
        load(0,"001",x"FFFFBEEF");
        load(0,"101",x"0000BEEF");
        load(3,"100",x"000000DE");
        store(8,"001",x"00008001");
        load(8,"001",x"FFFF8001");
        load(8,"101",x"00008001");
        store(10,"000",x"12345680");
        load(10,"000",x"FFFFFF80");
        load(10,"100",x"00000080");
        load(11,"100",x"00000000");
        store(255,"000",x"0000007F");
        store(255,"010",x"FFFFFFFF");
        load(255,"100",x"0000007F");
        load(255,"010",x"00000000");
        report "DM: todas las pruebas correctas" severity note;
        wait;
    end process;
end architecture;
