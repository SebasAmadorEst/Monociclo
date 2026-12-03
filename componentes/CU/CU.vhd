library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity CU is
    port (
        Opcode : in std_logic_vector(6 downto 0);
        Function3 : in std_logic_vector(2 downto 0);
        Function7 : in std_logic_vector(6 downto 0);
        ImmSrc : out std_logic_vector(2 downto 0);
        ALUASrc : out std_logic;
        ALUBSrc : out std_logic;
        ALUOp : out std_logic_vector(3 downto 0);
        RUWr : out std_logic;
        RUDataWrSrc : out std_logic_vector(1 downto 0);
        BrOp : out std_logic_vector(4 downto 0);
        DMWr : out std_logic;
        DMCtrl : out std_logic_vector(2 downto 0)
    );
end entity;
architecture Behavioral of CU is
begin
    process(all)
    begin
        ImmSrc <= "000";
        ALUASrc <= '0';
        ALUBSrc <= '0';
        ALUOp <= "0000";
        RUWr <= '0';
        RUDataWrSrc <= "00";
        BrOp <= "00000";
        DMWr <= '0';
        DMCtrl <= "000";
        case Opcode is
            when "0110011" => -- R
                RUWr <= '1'; ALUOp <= Function7(5) & Function3;
            when "0010011" => -- I aritmetica
                RUWr <= '1'; ALUBSrc <= '1';
                if Function3 = "101" or Function3 = "001" then
                    ALUOp <= Function7(5) & Function3;
                else
                    ALUOp <= '0' & Function3;
                end if;
            when "0000011" => -- Load
                RUWr <= '1'; ALUBSrc <= '1'; RUDataWrSrc <= "01";
                DMCtrl <= Function3;
            when "0100011" => -- Store
                ImmSrc <= "001"; ALUBSrc <= '1'; DMWr <= '1';
                DMCtrl <= Function3;
            when "1100011" => -- Branch
                ImmSrc <= "101"; ALUASrc <= '1'; ALUBSrc <= '1';
                BrOp <= "01" & Function3;
            when "1101111" => -- JAL
                ImmSrc <= "110"; ALUASrc <= '1'; ALUBSrc <= '1';
                RUWr <= '1'; RUDataWrSrc <= "10"; BrOp <= "11111";
            when "0110111" => -- LUI (integracion: forzar A a cero)
                ImmSrc <= "010"; ALUBSrc <= '1'; RUWr <= '1';
            when others => null;
        end case;
    end process;
end architecture;
