-- Maquina de estados que coordena escolha, pagamento, produto e troco.
library ieee;
use ieee.std_logic_1164.all;

entity controle_maquina_estados is
    port (
        clk                       : in  std_logic;
        reset                     : in  std_logic;
        produto_selecionado       : in  std_logic;
        moeda_in                  : in  std_logic_vector(1 downto 0);
        moeda_valida              : in  std_logic;
        desistir                  : in  std_logic;
        tem_estoque               : in  std_logic;
        soma_menor_preco          : in  std_logic;
        soma_igual_preco          : in  std_logic;
        soma_maior_preco          : in  std_logic;
        soma_maior_ou_igual_preco : in  std_logic;
        habilita_soma             : out std_logic;
        libera_salgado            : out std_logic;
        libera_troco              : out std_logic;
        libera_todas_as_moedas    : out std_logic;
        limpa_soma                : out std_logic;
        aviso_sem_estoque         : out std_logic;
        moeda_rejeitada           : out std_logic
    );
end entity controle_maquina_estados;

architecture rtl of controle_maquina_estados is
    type estado_t is (
        ST_INICIO,
        ST_ESCOLHA,
        ST_VERIFICA_ESTOQUE,
        ST_SEM_ESTOQUE,
        ST_RECEBE_MOEDAS,
        ST_DEVOLVE_MOEDAS,
        ST_LIBERA_SALGADO,
        ST_LIBERA_TROCO,
        ST_FINALIZA
    );

    signal estado_atual, proximo_estado : estado_t;
begin
    process(clk, reset)
    begin
        if reset = '1' then
            estado_atual <= ST_INICIO;
        elsif rising_edge(clk) then
            estado_atual <= proximo_estado;
        end if;
    end process;

    process(
        estado_atual,
        produto_selecionado,
        tem_estoque,
        desistir,
        soma_maior_ou_igual_preco,
        soma_igual_preco,
        soma_maior_preco
    )
    begin
        proximo_estado <= estado_atual;

        case estado_atual is
            when ST_INICIO =>
                proximo_estado <= ST_ESCOLHA;

            when ST_ESCOLHA =>
                if produto_selecionado = '1' then
                    proximo_estado <= ST_VERIFICA_ESTOQUE;
                end if;

            when ST_VERIFICA_ESTOQUE =>
                if tem_estoque = '1' then
                    proximo_estado <= ST_RECEBE_MOEDAS;
                else
                    proximo_estado <= ST_SEM_ESTOQUE;
                end if;

            when ST_SEM_ESTOQUE =>
                proximo_estado <= ST_ESCOLHA;

            when ST_RECEBE_MOEDAS =>
                if desistir = '1' then
                    proximo_estado <= ST_DEVOLVE_MOEDAS;
                elsif soma_maior_ou_igual_preco = '1' then
                    proximo_estado <= ST_LIBERA_SALGADO;
                end if;

            when ST_DEVOLVE_MOEDAS =>
                proximo_estado <= ST_ESCOLHA;

            when ST_LIBERA_SALGADO =>
                if soma_maior_preco = '1' then
                    proximo_estado <= ST_LIBERA_TROCO;
                elsif soma_igual_preco = '1' then
                    proximo_estado <= ST_FINALIZA;
                else
                    proximo_estado <= ST_FINALIZA;
                end if;

            when ST_LIBERA_TROCO =>
                proximo_estado <= ST_FINALIZA;

            when ST_FINALIZA =>
                proximo_estado <= ST_ESCOLHA;
        end case;
    end process;

    process(estado_atual, moeda_in, moeda_valida)
    begin
        habilita_soma          <= '0';
        libera_salgado         <= '0';
        libera_troco           <= '0';
        libera_todas_as_moedas <= '0';
        limpa_soma             <= '0';
        aviso_sem_estoque      <= '0';
        moeda_rejeitada        <= '0';

        case estado_atual is
            when ST_INICIO =>
                limpa_soma <= '1';

            when ST_SEM_ESTOQUE =>
                aviso_sem_estoque <= '1';

            when ST_RECEBE_MOEDAS =>
                habilita_soma <= '1';
                if moeda_in /= "00" and moeda_valida = '0' then
                    moeda_rejeitada <= '1';
                end if;

            when ST_DEVOLVE_MOEDAS =>
                libera_todas_as_moedas <= '1';
                limpa_soma             <= '1';

            when ST_LIBERA_SALGADO =>
                libera_salgado <= '1';

            when ST_LIBERA_TROCO =>
                libera_troco <= '1';

            when ST_FINALIZA =>
                limpa_soma <= '1';

            when others =>
                null;
        end case;
    end process;
end architecture rtl;
