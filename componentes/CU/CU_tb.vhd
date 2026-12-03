library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity CU_tb is end entity;
architecture testbench of CU_tb is
    signal Opcode : std_logic_vector(6 downto 0);
    signal Function3 : std_logic_vector(2 downto 0);
    signal Function7 : std_logic_vector(6 downto 0);
    signal ImmSrc : std_logic_vector(2 downto 0);
    signal ALUASrc : std_logic;
    signal ALUBSrc : std_logic;
    signal ALUOp : std_logic_vector(3 downto 0);
    signal RUWr : std_logic;
    signal RUDataWrSrc : std_logic_vector(1 downto 0);
    signal BrOp : std_logic_vector(4 downto 0);
    signal DMWr : std_logic;
    signal DMCtrl : std_logic_vector(2 downto 0);
begin
    uut: entity work.CU port map(
        Opcode => Opcode,
        Function3 => Function3,
        Function7 => Function7,
        ImmSrc => ImmSrc,
        ALUASrc => ALUASrc,
        ALUBSrc => ALUBSrc,
        ALUOp => ALUOp,
        RUWr => RUWr,
        RUDataWrSrc => RUDataWrSrc,
        BrOp => BrOp,
        DMWr => DMWr,
        DMCtrl => DMCtrl
    );
    process
        procedure check(name : string; op : std_logic_vector(6 downto 0); f3 : std_logic_vector(2 downto 0); f7 : std_logic_vector(6 downto 0); expected : std_logic_vector(20 downto 0)) is
            variable actual : std_logic_vector(20 downto 0);
        begin
            Opcode <= op; Function3 <= f3; Function7 <= f7;
            wait for 10 ns;
            actual := ImmSrc & ALUASrc & ALUBSrc & ALUOp & RUWr & RUDataWrSrc & BrOp & DMWr & DMCtrl;
            assert actual = expected
                report "ERROR CU: " & name & " esperado 0x" & to_hstring(expected) & " obtenido 0x" & to_hstring(actual) severity error;
            report "OK: " & name severity note;
        end procedure;
    begin
        check("ADD", "0110011", "000", "0000000", "000000000100000000000");
        check("SUB", "0110011", "000", "0100000", "000001000100000000000");
        check("SLL", "0110011", "001", "0000000", "000000001100000000000");
        check("SLT", "0110011", "010", "0000000", "000000010100000000000");
        check("SLTU", "0110011", "011", "0000000", "000000011100000000000");
        check("XOR", "0110011", "100", "0000000", "000000100100000000000");
        check("SRL", "0110011", "101", "0000000", "000000101100000000000");
        check("SRA", "0110011", "101", "0100000", "000001101100000000000");
        check("OR", "0110011", "110", "0000000", "000000110100000000000");
        check("AND", "0110011", "111", "0000000", "000000111100000000000");
        check("ADDI", "0010011", "000", "1111111", "000010000100000000000");
        check("SRAI", "0010011", "101", "0100000", "000011101100000000000");
        check("SRLI", "0010011", "101", "0000000", "000010101100000000000");
        check("SLLI", "0010011", "001", "0000000", "000010001100000000000");
        check("SLTI", "0010011", "010", "0000000", "000010010100000000000");
        check("SLTIU", "0010011", "011", "0000000", "000010011100000000000");
        check("XORI", "0010011", "100", "0000000", "000010100100000000000");
        check("ORI", "0010011", "110", "0000000", "000010110100000000000");
        check("ANDI", "0010011", "111", "0000000", "000010111100000000000");
        check("LB", "0000011", "000", "0000000", "000010000101000000000");
        check("LH", "0000011", "001", "0000000", "000010000101000000001");
        check("LW", "0000011", "010", "0000000", "000010000101000000010");
        check("LBU", "0000011", "100", "0000000", "000010000101000000100");
        check("LHU", "0000011", "101", "0000000", "000010000101000000101");
        check("SB", "0100011", "000", "0000000", "001010000000000001000");
        check("SH", "0100011", "001", "0000000", "001010000000000001001");
        check("SW", "0100011", "010", "0000000", "001010000000000001010");
        check("BEQ", "1100011", "000", "0000000", "101110000000010000000");
        check("BNE", "1100011", "001", "0000000", "101110000000010010000");
        check("BLT", "1100011", "100", "0000000", "101110000000011000000");
        check("BGE", "1100011", "101", "0000000", "101110000000011010000");
        check("BLTU", "1100011", "110", "0000000", "101110000000011100000");
        check("BGEU", "1100011", "111", "0000000", "101110000000011110000");
        check("JAL", "1101111", "000", "0000000", "110110000110111110000");
        check("LUI", "0110111", "111", "1111111", "010010000100000000000");
        check("Opcode desconocido", "0000000", "111", "1111111", "000000000000000000000");
        report "CU: TODAS LAS 36 PRUEBAS CORRECTAS" severity note;
        wait;
    end process;
end architecture;
