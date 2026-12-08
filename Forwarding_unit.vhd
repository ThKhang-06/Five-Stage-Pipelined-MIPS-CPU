library ieee;
use ieee.std_logic_1164.all;

entity Forwarding_unit is
    port (
        EX_MEM_WriteReg, MEM_WB_WriteReg, ID_EX_Rs, ID_EX_Rt : in std_logic_vector(4 downto 0);
        EX_MEM_RegWrite, MEM_WB_RegWrite : in std_logic;
        Ex_Ne0, Mem_Ne0, Cmp_Ex_A, Cmp_Ex_B, Cmp_Mem_A, Cmp_Mem_B : out std_logic;
        ForwardA, ForwardB : out std_logic_vector(1 downto 0)
    );
end entity;

architecture rtl of Forwarding_unit is
    signal ex_a, ex_b, mem_a, mem_b : std_logic;
begin
    Ex_Ne0 <= '1' when EX_MEM_WriteReg /= "00000" else '0';
    Mem_Ne0 <= '1' when MEM_WB_WriteReg /= "00000" else '0';
    ex_a <= '1' when EX_MEM_WriteReg = ID_EX_Rs else '0';
    ex_b <= '1' when EX_MEM_WriteReg = ID_EX_Rt else '0';
    mem_a <= '1' when MEM_WB_WriteReg = ID_EX_Rs else '0';
    mem_b <= '1' when MEM_WB_WriteReg = ID_EX_Rt else '0';
    Cmp_Ex_A <= ex_a;
    Cmp_Ex_B <= ex_b;
    Cmp_Mem_A <= mem_a;
    Cmp_Mem_B <= mem_b;
    ForwardA <= "10" when EX_MEM_RegWrite = '1' and EX_MEM_WriteReg /= "00000" and ex_a = '1' else
                "01" when MEM_WB_RegWrite = '1' and MEM_WB_WriteReg /= "00000" and mem_a = '1' else "00";
    ForwardB <= "10" when EX_MEM_RegWrite = '1' and EX_MEM_WriteReg /= "00000" and ex_b = '1' else
                "01" when MEM_WB_RegWrite = '1' and MEM_WB_WriteReg /= "00000" and mem_b = '1' else "00";
end architecture;
