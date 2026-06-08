library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_top_level is
end entity tb_top_level;

architecture sim of tb_top_level is
    constant CLK_PERIOD : time := 10 ns;

    signal clk                    : std_logic := '0';
    signal reset                  : std_logic := '0';
    signal tipo_do_salgado        : std_logic_vector(2 downto 0) := "000";
    signal produto_selecionado    : std_logic := '0';
    signal moeda_in               : std_logic_vector(1 downto 0) := "00";
    signal moeda_valida           : std_logic := '0';
    signal desistir               : std_logic := '0';
    signal estoque                : std_logic_vector(4 downto 0) := "11111";
    signal libera_salgado         : std_logic;
    signal libera_troco           : std_logic;
    signal libera_todas_as_moedas : std_logic;
    signal limpa_soma             : std_logic;
    signal aviso_sem_estoque      : std_logic;
    signal moeda_rejeitada        : std_logic;
    signal valor_troco            : unsigned(5 downto 0);
    signal display_unidade        : std_logic_vector(6 downto 0);
    signal display_centavos       : std_logic_vector(6 downto 0);
    signal display_centavos_dezena  : std_logic_vector(6 downto 0);
    signal display_centavos_unidade : std_logic_vector(6 downto 0);

    constant SEG_0 : std_logic_vector(6 downto 0) := "1111110";
    constant SEG_1 : std_logic_vector(6 downto 0) := "0110000";
    constant SEG_2 : std_logic_vector(6 downto 0) := "1101101";
    constant SEG_3 : std_logic_vector(6 downto 0) := "1111001";
    constant SEG_5 : std_logic_vector(6 downto 0) := "1011011";
    constant SEG_7 : std_logic_vector(6 downto 0) := "1110000";
begin
    clk <= not clk after CLK_PERIOD / 2;

    uut : entity work.top_level
        generic map (
            DEBOUNCE_CONTAGEM => 2
        )
        port map (
            clk                      => clk,
            reset                    => reset,
            tipo_do_salgado          => tipo_do_salgado,
            produto_selecionado      => produto_selecionado,
            moeda_in                 => moeda_in,
            moeda_valida             => moeda_valida,
            desistir                 => desistir,
            estoque                  => estoque,
            libera_salgado           => libera_salgado,
            libera_troco             => libera_troco,
            libera_todas_as_moedas   => libera_todas_as_moedas,
            limpa_soma               => limpa_soma,
            aviso_sem_estoque        => aviso_sem_estoque,
            moeda_rejeitada          => moeda_rejeitada,
            valor_troco              => valor_troco,
            display_unidade          => display_unidade,
            display_centavos         => display_centavos,
            display_centavos_dezena  => display_centavos_dezena,
            display_centavos_unidade => display_centavos_unidade
        );

    stimulus : process
        procedure wait_cycles(n : natural) is
        begin
            for i in 1 to n loop
                wait until rising_edge(clk);
            end loop;
        end procedure;

        procedure wait_for_high(signal s : in std_logic; constant nome : in string) is
            variable achou : boolean := false;
        begin
            for i in 1 to 40 loop
                wait until rising_edge(clk);
                if s = '1' then
                    achou := true;
                    exit;
                end if;
            end loop;

            assert achou
                report nome & " nao foi ativado no tempo esperado"
                severity failure;
        end procedure;

        procedure aplica_reset is
        begin
            reset               <= '1';
            produto_selecionado <= '0';
            moeda_in            <= "00";
            moeda_valida        <= '0';
            desistir            <= '0';
            wait_cycles(10);
            reset <= '0';
            wait_cycles(10);
        end procedure;

        procedure seleciona_produto(
            constant tipo : in std_logic_vector(2 downto 0);
            constant est  : in std_logic_vector(4 downto 0)
        ) is
        begin
            tipo_do_salgado     <= tipo;
            estoque             <= est;
            wait_cycles(8);
            produto_selecionado <= '1';
            wait_cycles(8);
            produto_selecionado <= '0';
            wait_cycles(8);
        end procedure;

        procedure inserir_moeda(constant codigo : in std_logic_vector(1 downto 0)) is
        begin
            moeda_in     <= codigo;
            wait_cycles(8);
            moeda_valida <= '1';
            wait_cycles(8);
            moeda_valida <= '0';
            moeda_in     <= "00";
            wait_cycles(8);
        end procedure;
    begin
        aplica_reset;

        -- Produto sem estoque: estoque(0) = 0 para batata frita grande.
        seleciona_produto("000", "11110");
        wait_for_high(aviso_sem_estoque, "aviso_sem_estoque");

        aplica_reset;

        -- Produto com estoque e moedas validas: tortilha grande custa 14 unidades.
        seleciona_produto("011", "11111");

        inserir_moeda("01"); -- R$ 0,25, soma interna +1
        assert display_unidade = SEG_0
            report "Display de unidade deveria mostrar 0 apos R$ 0,25"
            severity failure;
        assert display_centavos_dezena = SEG_2 and display_centavos_unidade = SEG_5
            report "Displays de centavos deveriam mostrar 25 apos R$ 0,25"
            severity failure;

        inserir_moeda("10"); -- R$ 0,50, soma total 3 = R$ 0,75
        assert display_unidade = SEG_0
            report "Display de unidade deveria mostrar 0 apos R$ 0,75"
            severity failure;
        assert display_centavos_dezena = SEG_7 and display_centavos_unidade = SEG_5
            report "Displays de centavos deveriam mostrar 75 apos R$ 0,75"
            severity failure;

        inserir_moeda("11"); -- R$ 1,00, soma total 7 = R$ 1,75
        assert display_unidade = SEG_1
            report "Display de unidade deveria mostrar 1 apos R$ 1,75"
            severity failure;
        assert display_centavos_dezena = SEG_7 and display_centavos_unidade = SEG_5
            report "Displays de centavos deveriam mostrar 75 apos R$ 1,75"
            severity failure;

        -- Moeda invalida: nao soma e ativa moeda_rejeitada.
        moeda_in <= "01";
        wait_cycles(8);
        wait_for_high(moeda_rejeitada, "moeda_rejeitada");
        moeda_in <= "00";
        wait_cycles(8);
        assert display_unidade = SEG_1
            report "Moeda invalida nao deveria alterar a unidade"
            severity failure;
        assert display_centavos_dezena = SEG_7 and display_centavos_unidade = SEG_5
            report "Moeda invalida nao deveria alterar os centavos"
            severity failure;

        -- Desistencia antes de completar a compra.
        desistir <= '1';
        wait_cycles(8);
        desistir <= '0';
        wait_for_high(libera_todas_as_moedas, "libera_todas_as_moedas");
        assert limpa_soma = '1'
            report "Desistencia deveria ativar limpa_soma junto com libera_todas_as_moedas"
            severity failure;

        aplica_reset;

        -- Compra exata: batata frita media custa 6 unidades = R$ 1,50.
        seleciona_produto("001", "11111");
        inserir_moeda("11"); -- +4
        inserir_moeda("10"); -- +2, total 6
        wait_for_high(libera_salgado, "libera_salgado na compra exata");
        assert libera_troco = '0'
            report "Compra exata nao deveria liberar troco"
            severity failure;

        aplica_reset;

        -- Compra com troco: batata frita grande custa 10 unidades; pagar 12 gera troco 2.
        seleciona_produto("000", "11111");
        inserir_moeda("11"); -- +4
        inserir_moeda("11"); -- +4
        inserir_moeda("11"); -- +4, total 12
        wait_for_high(libera_salgado, "libera_salgado na compra com troco");
        wait_for_high(libera_troco, "libera_troco");
        assert valor_troco = to_unsigned(2, valor_troco'length)
            report "Valor do troco deveria ser 2 unidades internas, ou R$ 0,50"
            severity failure;

        aplica_reset;
        assert limpa_soma = '1' or display_unidade = SEG_0
            report "Reset deveria limpar a soma"
            severity failure;

        report "Todos os testes do top_level passaram" severity note;
        wait;
    end process;
end architecture sim;
