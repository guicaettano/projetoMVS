-- Acumula uma moeda por borda de validacao e armazena o pagamento atual.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity acumulador_moedas is
    port (
        clk           : in  std_logic;
        reset         : in  std_logic;
        limpa_soma    : in  std_logic;
        habilita_soma : in  std_logic;
        moeda_in      : in  std_logic_vector(1 downto 0);
        moeda_valida  : in  std_logic;
        soma          : out unsigned(5 downto 0)
    );
end entity acumulador_moedas;

architecture rtl of acumulador_moedas is
    signal soma_reg         : unsigned(5 downto 0) := (others => '0');
    signal moeda_valida_ant : std_logic := '0';
begin
    soma <= soma_reg;

    process(clk, reset)
    begin
        if reset = '1' then
            soma_reg         <= (others => '0');
            moeda_valida_ant <= '0';
        elsif rising_edge(clk) then
            if limpa_soma = '1' then
                soma_reg         <= (others => '0');
                moeda_valida_ant <= '0';
            else
                if habilita_soma = '1' and moeda_valida = '1' and moeda_valida_ant = '0' then
                    case moeda_in is
                        when "01" =>
                            soma_reg <= soma_reg + 1;
                        when "10" =>
                            soma_reg <= soma_reg + 2;
                        when "11" =>
                            soma_reg <= soma_reg + 4;
                        when others =>
                            soma_reg <= soma_reg;
                    end case;
                end if;

                moeda_valida_ant <= moeda_valida;
            end if;
        end if;
    end process;
end architecture rtl;
