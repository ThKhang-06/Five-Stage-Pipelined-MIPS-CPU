library ieee;
use ieee.std_logic_1164.all;

entity WB_ID_Bypass is
    port (
        ReadA, ReadB, ResultW : in std_logic_vector(31 downto 0);
        Rs, Rt, WriteRegW : in std_logic_vector(4 downto 0);
        RegWriteW : in std_logic;
        DataA, DataB : out std_logic_vector(31 downto 0)
    );
end entity;

architecture rtl of WB_ID_Bypass is
begin
    DataA <= ResultW when RegWriteW = '1' and WriteRegW /= "00000" and WriteRegW = Rs else ReadA;
    DataB <= ResultW when RegWriteW = '1' and WriteRegW /= "00000" and WriteRegW = Rt else ReadB;
end architecture;
