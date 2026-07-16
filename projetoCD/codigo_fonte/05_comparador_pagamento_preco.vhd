-- Compara pagamento e preco e calcula o troco quando o pagamento e maior.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity comparador_pagamento_preco is
    port (
        soma                       : in  unsigned(5 downto 0);
        preco                      : in  unsigned(3 downto 0);
        soma_menor_preco           : out std_logic;
        soma_igual_preco           : out std_logic;
        soma_maior_preco           : out std_logic;
        soma_maior_ou_igual_preco  : out std_logic;
        valor_troco                : out unsigned(5 downto 0)
    );
end entity comparador_pagamento_preco;

architecture rtl of comparador_pagamento_preco is
    signal preco_ext : unsigned(5 downto 0);
begin
    preco_ext <= resize(preco, soma'length);

    soma_menor_preco          <= '1' when soma < preco_ext else '0';
    soma_igual_preco          <= '1' when soma = preco_ext else '0';
    soma_maior_preco          <= '1' when soma > preco_ext else '0';
    soma_maior_ou_igual_preco <= '1' when soma >= preco_ext else '0';

    process(soma, preco_ext)
    begin
        if soma > preco_ext then
            valor_troco <= soma - preco_ext;
        else
            valor_troco <= (others => '0');
        end if;
    end process;
end architecture rtl;
