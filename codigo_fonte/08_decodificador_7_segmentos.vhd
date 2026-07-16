-- Converte um digito decimal no padrao dos sete segmentos internos.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity decodificador_7_segmentos is
    port (
        digito    : in  unsigned(3 downto 0);
        segmentos : out std_logic_vector(6 downto 0)
    );
end entity decodificador_7_segmentos;

architecture rtl of decodificador_7_segmentos is
begin
    process(digito)
    begin
        case digito is
            when "0000" =>
                segmentos <= "1111110"; -- 0
            when "0001" =>
                segmentos <= "0110000"; -- 1
            when "0010" =>
                segmentos <= "1101101"; -- 2
            when "0011" =>
                segmentos <= "1111001"; -- 3
            when "0100" =>
                segmentos <= "0110011"; -- 4
            when "0101" =>
                segmentos <= "1011011"; -- 5
            when "0110" =>
                segmentos <= "1011111"; -- 6
            when "0111" =>
                segmentos <= "1110000"; -- 7
            when "1000" =>
                segmentos <= "1111111"; -- 8
            when "1001" =>
                segmentos <= "1111011"; -- 9
            when others =>
                segmentos <= "0000001"; -- traco
        end case;
    end process;
end architecture rtl;
