library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity monociclo is
    port (
        clk, reset : in std_logic;
        dbg_pc, dbg_instr : out std_logic_vector(31 downto 0)
    );
end entity;

architecture Structural of monociclo is
    signal pc_actual, pc_next, pc4, rs1_data, rs2_data : std_logic_vector(31 downto 0);
    signal instr : std_logic_vector(31 downto 0) := (others => '0');
    signal imm_raw, imm_ext, alu_a, alu_b, alu_result, dm_data, wb : std_logic_vector(31 downto 0);
    signal imm_src, dm_ctrl : std_logic_vector(2 downto 0);
    signal alu_op : std_logic_vector(3 downto 0);
    signal br_op : std_logic_vector(4 downto 0);
    signal wb_src : std_logic_vector(1 downto 0);
    signal a_src, b_src, ru_wr, dm_wr, branch_taken, ru_enable, dm_pulse : std_logic := '0';
    signal store_addr, store_data : std_logic_vector(31 downto 0) := (others => '0');
    signal store_ctrl : std_logic_vector(2 downto 0) := "000";
    signal mem_addr : std_logic_vector(31 downto 0);
    signal mem_ctrl : std_logic_vector(2 downto 0);
begin
    u_pc: entity work.PC port map(clk, reset, pc_next, pc_actual);
    u_muxpc: entity work.MuxPC port map(pc_actual, alu_result, branch_taken, pc_next);
    u_im: entity work.IM port map(pc_actual, instr);
    u_cu: entity work.CU port map(Opcode => instr(6 downto 0), Function3 => instr(14 downto 12), Function7 => instr(31 downto 25), ImmSrc => imm_src, ALUASrc => a_src, ALUBSrc => b_src, ALUOp => alu_op, RUWr => ru_wr, RUDataWrSrc => wb_src, BrOp => br_op, DMWr => dm_wr, DMCtrl => dm_ctrl);
    ru_enable <= ru_wr and not reset;
    u_ru: entity work.RU port map(clk, ru_enable, instr(19 downto 15), instr(24 downto 20), instr(11 downto 7), wb, rs1_data, rs2_data);
    u_iu: entity work.IU port map(instr(31 downto 7), imm_src, imm_raw);
    -- Load siempre usa los 12 bits con signo; IU no recibe opcode.
    imm_ext <= std_logic_vector(resize(signed(instr(31 downto 20)),32)) when instr(6 downto 0) = "0000011" else imm_raw;
    alu_a <= (others => '0') when instr(6 downto 0) = "0110111" else pc_actual when a_src = '1' else rs1_data;
    alu_b <= imm_ext when b_src = '1' else rs2_data;
    u_alu: entity work.ALU port map(alu_a, alu_b, alu_op, alu_result);
    u_bu: entity work.BU port map(rs1_data, rs2_data, br_op, branch_taken);
    -- Capturar store al flanco ascendente; mantener sus entradas estables
    -- durante la fase alta, sin escribir con transitorios del nuevo PC.
    process(clk)
    begin
        if rising_edge(clk) then
            store_addr <= alu_result;
            store_data <= rs2_data;
            store_ctrl <= dm_ctrl;
            dm_pulse <= dm_wr and not reset;
        elsif falling_edge(clk) then
            dm_pulse <= '0';
        end if;
    end process;
    -- Un delta adicional para que direccion/control se estabilicen antes de habilitar DM.
    mem_addr <= store_addr when dm_pulse = '1' else alu_result;
    mem_ctrl <= store_ctrl when dm_pulse = '1' else dm_ctrl;
    -- DM recibe habilitacion y multiplexores en el mismo delta.
    block_dm: block
        signal write_enable : std_logic;
        signal data_to_mem : std_logic_vector(31 downto 0);
    begin
        write_enable <= dm_pulse;
        data_to_mem <= store_data;
        u_dm: entity work.DM port map(mem_addr, data_to_mem, write_enable, mem_ctrl, dm_data);
    end block;
    pc4 <= std_logic_vector(unsigned(pc_actual)+4);
    with wb_src select wb <= alu_result when "00", dm_data when "01", pc4 when "10", (others => '0') when others;
    dbg_pc <= pc_actual;
    dbg_instr <= instr;
end architecture;
