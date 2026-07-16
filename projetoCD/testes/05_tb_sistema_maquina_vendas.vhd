library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_sistema_maquina_vendas is
end entity;

architecture sim of tb_sistema_maquina_vendas is
    constant CLK_PERIOD : time := 20 ns;
    type inteiros_5_t is array (0 to 4) of integer;
    constant PRECOS : inteiros_5_t := (10, 6, 3, 14, 8);

    constant SEG_0 : std_logic_vector(6 downto 0) := "1111110";
    constant SEG_1 : std_logic_vector(6 downto 0) := "0110000";
    constant SEG_2 : std_logic_vector(6 downto 0) := "1101101";
    constant SEG_5 : std_logic_vector(6 downto 0) := "1011011";
    constant SEG_7 : std_logic_vector(6 downto 0) := "1110000";

    signal clk, reset, produto_selecionado, moeda_valida, desistir : std_logic := '0';
    signal tipo_do_salgado : std_logic_vector(2 downto 0) := "000";
    signal moeda_in        : std_logic_vector(1 downto 0) := "00";
    signal estoque         : std_logic_vector(4 downto 0) := "11111";
    signal libera_salgado, libera_troco, libera_todas_as_moedas : std_logic;
    signal limpa_soma, aviso_sem_estoque, moeda_rejeitada : std_logic;
    signal valor_troco : unsigned(5 downto 0);
    signal display_unidade : std_logic_vector(6 downto 0);
    signal display_centavos_dezena, display_centavos_unidade : std_logic_vector(6 downto 0);

    signal eventos_produto, eventos_troco, eventos_devolucao : natural := 0;
    signal eventos_sem_estoque, eventos_rejeicao : natural := 0;
    signal ultimo_troco : unsigned(5 downto 0) := (others => '0');
    signal simulando : boolean := true;
begin
    u_dut : entity work.sistema_maquina_vendas
        generic map (DEBOUNCE_CONTAGEM => 2)
        port map (
            clk => clk, reset => reset, tipo_do_salgado => tipo_do_salgado,
            produto_selecionado => produto_selecionado,
            moeda_in => moeda_in, moeda_valida => moeda_valida,
            desistir => desistir, estoque => estoque,
            libera_salgado => libera_salgado, libera_troco => libera_troco,
            libera_todas_as_moedas => libera_todas_as_moedas,
            limpa_soma => limpa_soma, aviso_sem_estoque => aviso_sem_estoque,
            moeda_rejeitada => moeda_rejeitada, valor_troco => valor_troco,
            display_unidade => display_unidade,
            display_centavos_dezena => display_centavos_dezena,
            display_centavos_unidade => display_centavos_unidade
        );

    clock_driver : process
    begin
        while simulando loop
            clk <= '0'; wait for CLK_PERIOD / 2;
            clk <= '1'; wait for CLK_PERIOD / 2;
        end loop;
        wait;
    end process;

    monitor : process(clk)
    begin
        if rising_edge(clk) then
            if libera_salgado = '1' then eventos_produto <= eventos_produto + 1; end if;
            if libera_troco = '1' then
                eventos_troco <= eventos_troco + 1;
                ultimo_troco <= valor_troco;
            end if;
            if libera_todas_as_moedas = '1' then eventos_devolucao <= eventos_devolucao + 1; end if;
            if aviso_sem_estoque = '1' then eventos_sem_estoque <= eventos_sem_estoque + 1; end if;
            if moeda_rejeitada = '1' then eventos_rejeicao <= eventos_rejeicao + 1; end if;
        end if;
    end process;

    stimulus : process
        procedure ciclos(n : natural) is
        begin
            for i in 1 to n loop
                wait until rising_edge(clk);
                wait for 1 ns;
            end loop;
        end procedure;

        procedure aplicar_reset is
        begin
            produto_selecionado <= '0'; moeda_valida <= '0'; desistir <= '0';
            moeda_in <= "00"; reset <= '1';
            ciclos(10);
            reset <= '0';
            ciclos(10);
        end procedure;

        procedure selecionar(
            constant codigo : std_logic_vector(2 downto 0);
            constant mapa   : std_logic_vector(4 downto 0)
        ) is
        begin
            tipo_do_salgado <= codigo; estoque <= mapa;
            ciclos(8);
            produto_selecionado <= '1'; ciclos(8);
            produto_selecionado <= '0'; ciclos(8);
        end procedure;

        procedure inserir(constant codigo : std_logic_vector(1 downto 0)) is
        begin
            moeda_in <= codigo; ciclos(8);
            moeda_valida <= '1'; ciclos(8);
            moeda_valida <= '0'; moeda_in <= "00"; ciclos(8);
        end procedure;

        procedure cancelar is
        begin
            desistir <= '1'; ciclos(8);
            desistir <= '0'; ciclos(8);
        end procedure;

        procedure pagar_exato(constant total : natural) is
            variable restante : natural := total;
        begin
            while restante >= 4 loop inserir("11"); restante := restante - 4; end loop;
            if restante >= 2 then inserir("10"); restante := restante - 2; end if;
            if restante = 1 then inserir("01"); end if;
        end procedure;

        variable antes_produto, antes_troco, antes_evento : natural;
        variable mapa : std_logic_vector(4 downto 0);
    begin
        aplicar_reset;

        -- Displays e todas as moedas durante uma transacao longa.
        selecionar("011", "11111"); -- preco 14 = R$ 3,50
        inserir("01");
        assert display_unidade = SEG_0 and display_centavos_dezena = SEG_2 and
               display_centavos_unidade = SEG_5
            report "Display deveria mostrar R$ 0,25" severity failure;
        inserir("10");
        assert display_unidade = SEG_0 and display_centavos_dezena = SEG_7 and
               display_centavos_unidade = SEG_5
            report "Display deveria mostrar R$ 0,75" severity failure;
        inserir("11");
        assert display_unidade = SEG_1 and display_centavos_dezena = SEG_7 and
               display_centavos_unidade = SEG_5
            report "Display deveria mostrar R$ 1,75" severity failure;

        -- KEY2 mantida: apenas uma moeda de R$ 1,00, total R$ 2,75.
        moeda_in <= "11"; ciclos(8); moeda_valida <= '1'; ciclos(20);
        assert display_unidade = SEG_2 and display_centavos_dezena = SEG_7 and
               display_centavos_unidade = SEG_5
            report "Validacao mantida contou mais de uma moeda" severity failure;
        moeda_valida <= '0'; moeda_in <= "00"; ciclos(8);

        -- Codigo de moeda sem KEY2: rejeita e nao altera o total.
        antes_evento := eventos_rejeicao;
        moeda_in <= "01"; ciclos(10);
        assert eventos_rejeicao > antes_evento report "Entrada sem validacao nao foi rejeitada" severity failure;
        assert display_unidade = SEG_2 and display_centavos_dezena = SEG_7 and
               display_centavos_unidade = SEG_5
            report "Entrada rejeitada alterou a soma" severity failure;
        moeda_in <= "00"; ciclos(8);

        antes_evento := eventos_devolucao;
        cancelar;
        assert eventos_devolucao > antes_evento report "Cancelamento nao devolveu moedas" severity failure;
        assert display_unidade = SEG_0 severity failure;

        -- Cada produto valido sem seu bit de estoque; depois, somente com seu bit.
        for p in 0 to 4 loop
            aplicar_reset;
            mapa := "11111"; mapa(p) := '0';
            antes_evento := eventos_sem_estoque;
            selecionar(std_logic_vector(to_unsigned(p, 3)), mapa);
            assert eventos_sem_estoque > antes_evento
                report "Falta de estoque nao detectada no produto " & integer'image(p)
                severity failure;

            aplicar_reset;
            mapa := (others => '0'); mapa(p) := '1';
            antes_evento := eventos_sem_estoque;
            selecionar(std_logic_vector(to_unsigned(p, 3)), mapa);
            cancelar;
            assert eventos_sem_estoque = antes_evento
                report "Bit de estoque errado usado no produto " & integer'image(p)
                severity failure;
        end loop;

        -- Os tres codigos de produto reservados devem ser recusados.
        for p in 5 to 7 loop
            aplicar_reset;
            antes_evento := eventos_sem_estoque;
            selecionar(std_logic_vector(to_unsigned(p, 3)), "11111");
            assert eventos_sem_estoque > antes_evento
                report "Produto invalido aceito: " & integer'image(p)
                severity failure;
        end loop;

        -- Compra exata para cada um dos cinco precos.
        for p in 0 to 4 loop
            aplicar_reset;
            selecionar(std_logic_vector(to_unsigned(p, 3)), "11111");
            antes_produto := eventos_produto; antes_troco := eventos_troco;
            pagar_exato(PRECOS(p)); ciclos(10);
            assert eventos_produto = antes_produto + 1
                report "Compra exata falhou no produto " & integer'image(p) severity failure;
            assert eventos_troco = antes_troco
                report "Compra exata gerou troco no produto " & integer'image(p) severity failure;
        end loop;

        -- Compra com troco para cada produto: preco-1 seguido de R$ 1,00 = troco 3 (R$ 0,75).
        for p in 0 to 4 loop
            aplicar_reset;
            selecionar(std_logic_vector(to_unsigned(p, 3)), "11111");
            antes_produto := eventos_produto; antes_troco := eventos_troco;
            for i in 1 to PRECOS(p) - 1 loop inserir("01"); end loop;
            inserir("11"); ciclos(10);
            assert eventos_produto = antes_produto + 1
                report "Compra com troco nao liberou produto " & integer'image(p) severity failure;
            assert eventos_troco = antes_troco + 1
                report "Troco nao liberado no produto " & integer'image(p) severity failure;
            assert ultimo_troco = to_unsigned(3, ultimo_troco'length)
                report "Valor de troco incorreto no produto " & integer'image(p) severity failure;
        end loop;

        report "PASSOU: integracao de todos os produtos, moedas e fluxos" severity note;
        simulando <= false;
        wait;
    end process;
end architecture;
