library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity de1_top is
    port (
        CLOCK_50 : in  std_logic;
        chaves   : in  std_logic_vector(9 downto 0);
        botoes   : in  std_logic_vector(3 downto 0); 
        LEDR     : out std_logic_vector(9 downto 0);
        LEDG     : out std_logic_vector(7 downto 0);
        display_centavos_unidade : out std_logic_vector(6 downto 0);
        display_centavos_dezena  : out std_logic_vector(6 downto 0);
        display_unidade_reais    : out std_logic_vector(6 downto 0);
        display_desligado        : out std_logic_vector(6 downto 0)
    );
end entity de1_top;

architecture rtl of de1_top is
    signal reset_s                  : std_logic;
    signal produto_selecionado_s    : std_logic;
    signal moeda_valida_s           : std_logic;
    signal desistir_s               : std_logic;
    signal tipo_do_salgado_s        : std_logic_vector(2 downto 0);
    signal moeda_in_s               : std_logic_vector(1 downto 0);
    signal estoque_s                : std_logic_vector(4 downto 0);
    signal libera_salgado_s         : std_logic;
    signal libera_troco_s           : std_logic;
    signal libera_todas_as_moedas_s : std_logic;
    signal limpa_soma_s             : std_logic;
    signal aviso_sem_estoque_s      : std_logic;
    signal moeda_rejeitada_s        : std_logic;
    signal valor_troco_s            : unsigned(5 downto 0);
    signal display_unidade_s        : std_logic_vector(6 downto 0);
    signal display_centavos_s       : std_logic_vector(6 downto 0);
    signal display_centavos_dezena_s  : std_logic_vector(6 downto 0);
    signal display_centavos_unidade_s : std_logic_vector(6 downto 0);
begin
    -- Os botoes da DE1 sao ativos em nivel baixo. O projeto interno usa ativo em nivel alto.
    reset_s               <= not botoes(0);
    produto_selecionado_s <= not botoes(1);
    moeda_valida_s        <= not botoes(2);
    desistir_s            <= not botoes(3);

    tipo_do_salgado_s <= chaves(2 downto 0);
    moeda_in_s        <= chaves(4 downto 3);
    estoque_s         <= chaves(9 downto 5);

    u_top_level : entity work.top_level
        generic map (
            DEBOUNCE_CONTAGEM => 500000
        )
        port map (
            clk                      => CLOCK_50,
            reset                    => reset_s,
            tipo_do_salgado          => tipo_do_salgado_s,
            produto_selecionado      => produto_selecionado_s,
            moeda_in                 => moeda_in_s,
            moeda_valida             => moeda_valida_s,
            desistir                 => desistir_s,
            estoque                  => estoque_s,
            libera_salgado           => libera_salgado_s,
            libera_troco             => libera_troco_s,
            libera_todas_as_moedas   => libera_todas_as_moedas_s,
            limpa_soma               => limpa_soma_s,
            aviso_sem_estoque        => aviso_sem_estoque_s,
            moeda_rejeitada          => moeda_rejeitada_s,
            valor_troco              => valor_troco_s,
            display_unidade          => display_unidade_s,
            display_centavos         => display_centavos_s,
            display_centavos_dezena  => display_centavos_dezena_s,
            display_centavos_unidade => display_centavos_unidade_s
        );

    LEDR(0) <= libera_salgado_s;
    LEDR(1) <= libera_troco_s;
    LEDR(2) <= libera_todas_as_moedas_s;
    LEDR(3) <= limpa_soma_s;
    LEDR(4) <= aviso_sem_estoque_s;
    LEDR(5) <= moeda_rejeitada_s;
    LEDR(9 downto 6) <= std_logic_vector(valor_troco_s(3 downto 0));

    LEDG(5 downto 0) <= std_logic_vector(valor_troco_s);
    LEDG(6) <= libera_salgado_s;
    LEDG(7) <= libera_troco_s;

    -- Displays da DE1 sao ativos em nivel baixo.
    display_centavos_unidade <= not display_centavos_unidade_s;
    display_centavos_dezena  <= not display_centavos_dezena_s;
    display_unidade_reais    <= not display_unidade_s;
    display_desligado        <= (others => '1');
end architecture rtl;
