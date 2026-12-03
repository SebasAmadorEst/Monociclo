library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity DM is
    port (
        Address : in std_logic_vector(31 downto 0);
        DataWr  : in std_logic_vector(31 downto 0);
        DMWr    : in std_logic;
        DMCtrl  : in std_logic_vector(2 downto 0);
        DataRd  : out std_logic_vector(31 downto 0)
    );
end entity;

architecture Behavioral of DM is
    type mem_type is array (0 to 255) of std_logic_vector(7 downto 0);
begin
    process(Address, DataWr, DMWr, DMCtrl)
        -- Variable persistente local: compatible con VHDL-2008.
        variable mem : mem_type := (others => (others => '0'));
        variable a : natural range 0 to 255;
    begin
        DataRd <= (others => '0');
        if not Is_X(Address(7 downto 0)) then
            a := to_integer(unsigned(Address(7 downto 0)));
            if DMWr = '1' then
                case DMCtrl is
                    when "000" => mem(a) := DataWr(7 downto 0);
                    when "001" =>
                        if a <= 254 then
                            mem(a) := DataWr(7 downto 0);
                            mem(a+1) := DataWr(15 downto 8);
                        end if;
                    when "010" =>
                        if a <= 252 then
                            for i in 0 to 3 loop
                                mem(a+i) := DataWr(8*i+7 downto 8*i);
                            end loop;
                        end if;
                    when others => null;
                end case;
            elsif DMWr = '0' then
                case DMCtrl is
                    when "000" => DataRd <= std_logic_vector(resize(signed(mem(a)),32));
                    when "001" =>
                        if a <= 254 then
                            DataRd <= std_logic_vector(resize(signed(std_logic_vector'(mem(a+1) & mem(a))),32));
                        end if;
                    when "010" =>
                        if a <= 252 then
                            DataRd <= mem(a+3) & mem(a+2) & mem(a+1) & mem(a);
                        end if;
                    when "100" => DataRd <= x"000000" & mem(a);
                    when "101" =>
                        if a <= 254 then
                            DataRd <= x"0000" & mem(a+1) & mem(a);
                        end if;
                    when others => null;
                end case;
            end if;
        end if;
    end process;
end architecture;
