library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity top_level is
    generic (
        DEBOUNCE_CONTAGEM : natural := 500000
    );
    port (
        clk                    : in  std_logic;
        reset                  : in  std_logic;
        tipo_do_salgado        : in  std_logic_vector(2 downto 0);
        produto_selecionado    : in  std_logic;
        moeda_in               : in  std_logic_vector(1 downto 0);
        moeda_valida           : in  std_logic;
        desistir               : in  std_logic;
        estoque                : in  std_logic_vector(4 downto 0);
        libera_salgado         : out std_logic;
        libera_troco           : out std_logic;
        libera_todas_as_moedas : out std_logic;
        limpa_soma             : out std_logic;
        aviso_sem_estoque      : out std_logic;
        moeda_rejeitada        : out std_logic;
        valor_troco            : out unsigned(5 downto 0);
        display_unidade        : out std_logic_vector(6 downto 0);
        display_centavos       : out std_logic_vector(6 downto 0);
        display_centavos_dezena  : out std_logic_vector(6 downto 0);
        display_centavos_unidade : out std_logic_vector(6 downto 0)
    );
end entity top_level;

architecture rtl of top_level is
    signal preco_s                    : unsigned(3 downto 0);
    signal soma_s                     : unsigned(5 downto 0);
    signal tem_estoque_s              : std_logic;
    signal habilita_soma_s            : std_logic;
    signal limpa_soma_s               : std_logic;
    signal soma_menor_preco_s         : std_logic;
    signal soma_igual_preco_s         : std_logic;
    signal soma_maior_preco_s         : std_logic;
    signal soma_maior_ou_igual_preco_s: std_logic;
    signal valor_troco_s              : unsigned(5 downto 0);
    signal digito_unidade_s           : unsigned(3 downto 0);
    signal digito_centavos_s          : unsigned(3 downto 0);
    signal digito_centavos_dezena_s   : unsigned(3 downto 0);
    signal digito_centavos_unidade_s  : unsigned(3 downto 0);
    signal reset_s                    : std_logic;
    signal produto_selecionado_s      : std_logic;
    signal moeda_valida_s             : std_logic;
    signal desistir_s                 : std_logic;
    signal tipo_do_salgado_s          : std_logic_vector(2 downto 0);
    signal moeda_in_s                 : std_logic_vector(1 downto 0);
    signal estoque_s                  : std_logic_vector(4 downto 0);
begin
    limpa_soma <= limpa_soma_s;
    valor_troco <= valor_troco_s;

    u_debounce_reset : entity work.debounce_entrada
        generic map (CONTAGEM_MAX => DEBOUNCE_CONTAGEM)
        port map (
            clk           => clk,
            entrada_bruta => reset,
            saida_limpa   => reset_s
        );

    u_debounce_produto_selecionado : entity work.debounce_entrada
        generic map (CONTAGEM_MAX => DEBOUNCE_CONTAGEM)
        port map (
            clk           => clk,
            entrada_bruta => produto_selecionado,
            saida_limpa   => produto_selecionado_s
        );

    u_debounce_moeda_valida : entity work.debounce_entrada
        generic map (CONTAGEM_MAX => DEBOUNCE_CONTAGEM)
        port map (
            clk           => clk,
            entrada_bruta => moeda_valida,
            saida_limpa   => moeda_valida_s
        );

    u_debounce_desistir : entity work.debounce_entrada
        generic map (CONTAGEM_MAX => DEBOUNCE_CONTAGEM)
        port map (
            clk           => clk,
            entrada_bruta => desistir,
            saida_limpa   => desistir_s
        );

    gen_debounce_tipo : for i in 0 to 2 generate
        u_debounce_tipo : entity work.debounce_entrada
            generic map (CONTAGEM_MAX => DEBOUNCE_CONTAGEM)
            port map (
                clk           => clk,
                entrada_bruta => tipo_do_salgado(i),
                saida_limpa   => tipo_do_salgado_s(i)
            );
    end generate;

    gen_debounce_moeda : for i in 0 to 1 generate
        u_debounce_moeda : entity work.debounce_entrada
            generic map (CONTAGEM_MAX => DEBOUNCE_CONTAGEM)
            port map (
                clk           => clk,
                entrada_bruta => moeda_in(i),
                saida_limpa   => moeda_in_s(i)
            );
    end generate;

    gen_debounce_estoque : for i in 0 to 4 generate
        u_debounce_estoque : entity work.debounce_entrada
            generic map (CONTAGEM_MAX => DEBOUNCE_CONTAGEM)
            port map (
                clk           => clk,
                entrada_bruta => estoque(i),
                saida_limpa   => estoque_s(i)
            );
    end generate;

    u_seletor_preco : entity work.seletor_preco
        port map (
            tipo_do_salgado => tipo_do_salgado_s,
            preco           => preco_s
        );

    u_verificador_estoque : entity work.verificador_estoque
        port map (
            tipo_do_salgado => tipo_do_salgado_s,
            estoque         => estoque_s,
            tem_estoque     => tem_estoque_s
        );

    u_somador_moedas : entity work.somador_moedas
        port map (
            clk           => clk,
            reset         => reset_s,
            limpa_soma    => limpa_soma_s,
            habilita_soma => habilita_soma_s,
            moeda_in      => moeda_in_s,
            moeda_valida  => moeda_valida_s,
            soma          => soma_s
        );

    u_comparador_pagamento : entity work.comparador_pagamento
        port map (
            soma                    => soma_s,
            preco                   => preco_s,
            soma_menor_preco        => soma_menor_preco_s,
            soma_igual_preco        => soma_igual_preco_s,
            soma_maior_preco        => soma_maior_preco_s,
            soma_maior_ou_igual_preco => soma_maior_ou_igual_preco_s,
            valor_troco             => valor_troco_s
        );

    u_controle : entity work.controle
        port map (
            clk                      => clk,
            reset                    => reset_s,
            produto_selecionado      => produto_selecionado_s,
            moeda_in                 => moeda_in_s,
            moeda_valida             => moeda_valida_s,
            desistir                 => desistir_s,
            tem_estoque              => tem_estoque_s,
            soma_menor_preco         => soma_menor_preco_s,
            soma_igual_preco         => soma_igual_preco_s,
            soma_maior_preco         => soma_maior_preco_s,
            soma_maior_ou_igual_preco => soma_maior_ou_igual_preco_s,
            habilita_soma            => habilita_soma_s,
            libera_salgado           => libera_salgado,
            libera_troco             => libera_troco,
            libera_todas_as_moedas   => libera_todas_as_moedas,
            limpa_soma               => limpa_soma_s,
            aviso_sem_estoque        => aviso_sem_estoque,
            moeda_rejeitada          => moeda_rejeitada
        );

    u_conversor_display : entity work.conversor_display
        port map (
            soma                    => soma_s,
            digito_unidade          => digito_unidade_s,
            digito_centavos         => digito_centavos_s,
            digito_centavos_dezena  => digito_centavos_dezena_s,
            digito_centavos_unidade => digito_centavos_unidade_s
        );

    u_decoder_unidade : entity work.decoder_7seg
        port map (
            digito   => digito_unidade_s,
            segmentos => display_unidade
        );

    u_decoder_centavos : entity work.decoder_7seg
        port map (
            digito   => digito_centavos_s,
            segmentos => display_centavos
        );

    u_decoder_centavos_dezena : entity work.decoder_7seg
        port map (
            digito    => digito_centavos_dezena_s,
            segmentos => display_centavos_dezena
        );

    u_decoder_centavos_unidade : entity work.decoder_7seg
        port map (
            digito    => digito_centavos_unidade_s,
            segmentos => display_centavos_unidade
        );
end architecture rtl;
