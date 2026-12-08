library ieee;
use ieee.std_logic_1164.all;

entity lpm_mux3 is
    port (
        data0x, data1x, data2x, data3x : in std_logic_vector(31 downto 0);
        sel : in std_logic_vector(1 downto 0);
        result : out std_logic_vector(31 downto 0)
    );
end entity;

architecture rtl of lpm_mux3 is
begin
    with sel select result <=
        data0x when "00",
        data1x when "01",
        data2x when "10",
        data3x when others;
end architecture;
