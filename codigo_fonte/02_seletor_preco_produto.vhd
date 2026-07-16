-- Converte o codigo do produto em preco, usando unidades de R$ 0,25.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity seletor_preco_produto is
    port (
        tipo_do_salgado : in  std_logic_vector(2 downto 0);
        preco           : out unsigned(3 downto 0)
    );
end entity seletor_preco_produto;

architecture rtl of seletor_preco_produto is
begin
    process(tipo_do_salgado)
    begin
        case tipo_do_salgado is
            when "000" =>
                preco <= "1010"; -- 10 = R$ 2,50
            when "001" =>
                preco <= "0110"; -- 6 = R$ 1,50
            when "010" =>
                preco <= "0011"; -- 3 = R$ 0,75
            when "011" =>
                preco <= "1110"; -- 14 = R$ 3,50
            when "100" =>
                preco <= "1000"; -- 8 = R$ 2,00
            when others =>
                preco <= "0000";
        end case;
    end process;
end architecture rtl;
