-- Entidade principal: liga o sistema aos recursos fisicos da placa Altera DE1.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity maquina_vendas_de1 is
    generic (
        -- Valores reais da DE1: 10 ms de debounce e 1 s de indicacao.
        -- Os genericos permitem acelerar apenas as simulacoes.
        DEBOUNCE_CONTAGEM : natural := 500000;
        INDICACAO_CICLOS  : natural := 50000000
    );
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
end entity maquina_vendas_de1;

architecture rtl of maquina_vendas_de1 is
    type contadores_indicacao_t is array (0 to 5) of natural range 0 to INDICACAO_CICLOS;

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
    signal display_centavos_dezena_s  : std_logic_vector(6 downto 0);
    signal display_centavos_unidade_s : std_logic_vector(6 downto 0);
    signal indicadores_s            : std_logic_vector(5 downto 0);
    signal indicadores_visiveis_s   : std_logic_vector(5 downto 0) := (others => '0');
    signal contadores_indicacao_s   : contadores_indicacao_t := (others => 0);
    signal valor_troco_visual_s      : unsigned(5 downto 0) := (others => '0');
    signal contador_troco_s          : natural range 0 to INDICACAO_CICLOS := 0;
begin
    -- Os botoes da DE1 sao ativos em nivel baixo. O projeto interno usa ativo em nivel alto.
    reset_s               <= not botoes(0);
    produto_selecionado_s <= not botoes(1);
    moeda_valida_s        <= not botoes(2);
    desistir_s            <= not botoes(3);

    tipo_do_salgado_s <= chaves(2 downto 0);
    moeda_in_s        <= chaves(4 downto 3);
    estoque_s         <= chaves(9 downto 5);

    u_sistema_maquina_vendas : entity work.sistema_maquina_vendas
        generic map (
            DEBOUNCE_CONTAGEM => DEBOUNCE_CONTAGEM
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
            display_centavos_dezena  => display_centavos_dezena_s,
            display_centavos_unidade => display_centavos_unidade_s
        );

    indicadores_s <= moeda_rejeitada_s & aviso_sem_estoque_s & limpa_soma_s &
                     libera_todas_as_moedas_s & libera_troco_s & libera_salgado_s;

    process(CLOCK_50)
    begin
        if rising_edge(CLOCK_50) then
            if reset_s = '1' then
                indicadores_visiveis_s <= (others => '0');
                contadores_indicacao_s <= (others => 0);
                valor_troco_visual_s    <= (others => '0');
                contador_troco_s        <= 0;
            else
                for i in 0 to 5 loop
                    if indicadores_s(i) = '1' then
                        indicadores_visiveis_s(i) <= '1';
                        contadores_indicacao_s(i) <= INDICACAO_CICLOS;
                    elsif contadores_indicacao_s(i) > 0 then
                        indicadores_visiveis_s(i) <= '1';
                        contadores_indicacao_s(i) <= contadores_indicacao_s(i) - 1;
                    else
                        indicadores_visiveis_s(i) <= '0';
                    end if;
                end loop;

                if libera_troco_s = '1' then
                    valor_troco_visual_s <= valor_troco_s;
                    contador_troco_s     <= INDICACAO_CICLOS;
                elsif contador_troco_s > 0 then
                    contador_troco_s <= contador_troco_s - 1;
                else
                    valor_troco_visual_s <= (others => '0');
                end if;
            end if;
        end if;
    end process;

    LEDR(5 downto 0) <= indicadores_visiveis_s;
    LEDR(9 downto 6) <= std_logic_vector(valor_troco_visual_s(3 downto 0));

    LEDG(5 downto 0) <= std_logic_vector(valor_troco_visual_s);
    LEDG(6) <= indicadores_visiveis_s(0);
    LEDG(7) <= indicadores_visiveis_s(1);

    -- Displays da DE1 sao ativos em nivel baixo.
    display_centavos_unidade <= not display_centavos_unidade_s;
    display_centavos_dezena  <= not display_centavos_dezena_s;
    display_unidade_reais    <= not display_unidade_s;
    display_desligado        <= (others => '1');
end architecture rtl;
