library ieee;
use ieee.std_logic_1164.all;

entity tb_controle_maquina_estados is
end entity;

architecture sim of tb_controle_maquina_estados is
    constant CLK_PERIOD : time := 20 ns;
    signal clk, reset, produto, desistir, tem_estoque : std_logic := '0';
    signal moeda_in : std_logic_vector(1 downto 0) := "00";
    signal moeda_valida, menor, igual, maior, maior_igual : std_logic := '0';
    signal habilita, libera_produto, libera_troco : std_logic;
    signal devolve, limpa, sem_estoque, rejeitada : std_logic;
    signal simulando : boolean := true;
begin
    u_dut : entity work.controle_maquina_estados
        port map (
            clk => clk, reset => reset,
            produto_selecionado => produto,
            moeda_in => moeda_in, moeda_valida => moeda_valida,
            desistir => desistir, tem_estoque => tem_estoque,
            soma_menor_preco => menor, soma_igual_preco => igual,
            soma_maior_preco => maior,
            soma_maior_ou_igual_preco => maior_igual,
            habilita_soma => habilita, libera_salgado => libera_produto,
            libera_troco => libera_troco,
            libera_todas_as_moedas => devolve, limpa_soma => limpa,
            aviso_sem_estoque => sem_estoque, moeda_rejeitada => rejeitada
        );

    clock_driver : process
    begin
        while simulando loop
            clk <= '0'; wait for CLK_PERIOD / 2;
            clk <= '1'; wait for CLK_PERIOD / 2;
        end loop;
        wait;
    end process;

    stimulus : process
        procedure borda is
        begin
            wait until rising_edge(clk);
            wait for 1 ns;
        end procedure;

        procedure limpar_condicoes is
        begin
            produto <= '0'; desistir <= '0'; tem_estoque <= '0';
            moeda_in <= "00"; moeda_valida <= '0';
            menor <= '0'; igual <= '0'; maior <= '0'; maior_igual <= '0';
            wait for 1 ns;
        end procedure;

        procedure entrar_recebe is
        begin
            tem_estoque <= '1'; produto <= '1';
            borda;                         -- ST_VERIFICA_ESTOQUE
            produto <= '0';
            borda;                         -- ST_RECEBE_MOEDAS
            assert habilita = '1' report "Somador nao habilitado" severity failure;
        end procedure;
    begin
        reset <= '1'; wait for 1 ns;
        assert limpa = '1' report "ST_INICIO deveria limpar" severity failure;
        reset <= '0'; borda;              -- ST_ESCOLHA
        assert habilita = '0' and limpa = '0' severity failure;

        -- Caminho sem estoque.
        tem_estoque <= '0'; produto <= '1'; borda;
        produto <= '0'; borda;
        assert sem_estoque = '1' report "ST_SEM_ESTOQUE nao sinalizou" severity failure;
        borda;
        assert sem_estoque = '0' severity failure;

        -- Recepcao, rejeicao combinacional e permanencia abaixo do preco.
        entrar_recebe;
        moeda_in <= "01"; moeda_valida <= '0'; wait for 1 ns;
        assert rejeitada = '1' report "Moeda sem validacao nao foi rejeitada" severity failure;
        moeda_valida <= '1'; wait for 1 ns;
        assert rejeitada = '0' report "Moeda validada foi marcada como rejeitada" severity failure;
        moeda_in <= "00"; moeda_valida <= '0'; menor <= '1';
        borda;
        assert habilita = '1' report "Saiu da recepcao com pagamento insuficiente" severity failure;

        -- Desistencia tem prioridade inclusive se o pagamento se tornar suficiente.
        desistir <= '1'; maior_igual <= '1'; igual <= '1';
        borda;
        assert devolve = '1' and limpa = '1'
            report "Prioridade da desistencia incorreta" severity failure;
        limpar_condicoes;
        borda;                            -- volta a ST_ESCOLHA

        -- Pagamento exato: produto, sem troco, finalizacao e limpeza.
        entrar_recebe;
        igual <= '1'; maior_igual <= '1';
        borda;
        assert libera_produto = '1' and libera_troco = '0'
            report "Compra exata nao liberou somente o produto" severity failure;
        borda;
        assert limpa = '1' and libera_troco = '0'
            report "Compra exata nao finalizou corretamente" severity failure;
        limpar_condicoes;
        borda;

        -- Pagamento maior: produto, troco e finalizacao em ciclos sucessivos.
        entrar_recebe;
        maior <= '1'; maior_igual <= '1';
        borda;
        assert libera_produto = '1' report "Produto nao liberado" severity failure;
        borda;
        assert libera_troco = '1' report "Troco nao liberado" severity failure;
        borda;
        assert limpa = '1' report "Compra com troco nao finalizou" severity failure;

        -- Reset assincrono a partir de um estado ativo.
        reset <= '1'; wait for 1 ns;
        assert limpa = '1' and libera_produto = '0' and libera_troco = '0'
            report "Reset assincrono da FSM incorreto" severity failure;
        reset <= '0';

        report "PASSOU: todos os estados e transicoes relevantes da FSM" severity note;
        simulando <= false;
        wait;
    end process;
end architecture;
