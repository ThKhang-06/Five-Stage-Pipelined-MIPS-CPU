library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity lpm_constant7 is
    port (result : out std_logic_vector(31 downto 0));
end entity;

architecture rtl of lpm_constant7 is
begin
    result <= std_logic_vector(to_unsigned(48, 32));
end architecture;
