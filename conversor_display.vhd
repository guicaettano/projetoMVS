library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity conversor_display is
    port (
        soma             : in  unsigned(5 downto 0);
        digito_unidade   : out unsigned(3 downto 0);
        digito_centavos  : out unsigned(3 downto 0);
        digito_centavos_dezena : out unsigned(3 downto 0);
        digito_centavos_unidade : out unsigned(3 downto 0)
    );
end entity conversor_display;

architecture rtl of conversor_display is
    signal valor_inteiro : integer range 0 to 63;
    signal unidade_i     : integer range 0 to 15;
    signal resto_i       : integer range 0 to 3;
    signal centavos_i    : integer range 0 to 75;
begin
    valor_inteiro <= to_integer(soma);
    unidade_i     <= valor_inteiro / 4;
    resto_i       <= valor_inteiro mod 4;

    process(resto_i)
    begin
        case resto_i is
            when 0 =>
                centavos_i <= 0;
            when 1 =>
                centavos_i <= 25;
            when 2 =>
                centavos_i <= 50;
            when others =>
                centavos_i <= 75;
        end case;
    end process;

    digito_unidade           <= to_unsigned(unidade_i, digito_unidade'length);
    digito_centavos          <= to_unsigned(centavos_i / 10, digito_centavos'length);
    digito_centavos_dezena   <= to_unsigned(centavos_i / 10, digito_centavos_dezena'length);
    digito_centavos_unidade  <= to_unsigned(centavos_i mod 10, digito_centavos_unidade'length);
end architecture rtl;
