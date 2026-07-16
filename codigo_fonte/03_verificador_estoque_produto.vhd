-- Consulta o bit de disponibilidade correspondente ao produto selecionado.
library ieee;
use ieee.std_logic_1164.all;

entity verificador_estoque_produto is
    port (
        tipo_do_salgado : in  std_logic_vector(2 downto 0);
        estoque         : in  std_logic_vector(4 downto 0);
        tem_estoque     : out std_logic
    );
end entity verificador_estoque_produto;

architecture rtl of verificador_estoque_produto is
begin
    process(tipo_do_salgado, estoque)
    begin
        case tipo_do_salgado is
            when "000" =>
                tem_estoque <= estoque(0);
            when "001" =>
                tem_estoque <= estoque(1);
            when "010" =>
                tem_estoque <= estoque(2);
            when "011" =>
                tem_estoque <= estoque(3);
            when "100" =>
                tem_estoque <= estoque(4);
            when others =>
                tem_estoque <= '0';
        end case;
    end process;
end architecture rtl;
