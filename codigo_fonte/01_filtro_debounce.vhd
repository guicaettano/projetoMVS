-- Sincroniza uma entrada fisica e aceita a mudanca somente apos estabilidade.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity filtro_debounce is
    generic (
        CONTAGEM_MAX : natural := 500000
    );
    port (
        clk           : in  std_logic;
        entrada_bruta : in  std_logic;
        saida_limpa   : out std_logic
    );
end entity filtro_debounce;

architecture rtl of filtro_debounce is
    signal sync_0       : std_logic := '0';
    signal sync_1       : std_logic := '0';
    signal estado       : std_logic := '0';
    signal ultimo_valor : std_logic := '0';
    signal contador     : natural range 0 to CONTAGEM_MAX := 0;
begin
    saida_limpa <= estado;

    process(clk)
    begin
        if rising_edge(clk) then
            sync_0 <= entrada_bruta;
            sync_1 <= sync_0;

            if sync_1 /= ultimo_valor then
                ultimo_valor <= sync_1;
                contador     <= 0;
            elsif contador < CONTAGEM_MAX then
                contador <= contador + 1;
            else
                estado <= ultimo_valor;
            end if;
        end if;
    end process;
end architecture rtl;
