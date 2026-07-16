library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_maquina_vendas_de1 is
end entity;

architecture sim of tb_maquina_vendas_de1 is
    constant CLK_PERIOD : time := 20 ns; -- CLOCK_50 real
    constant SEG_0_DE1  : std_logic_vector(6 downto 0) := not "1111110";
    constant SEG_1_DE1  : std_logic_vector(6 downto 0) := not "0110000";

    signal clock_50 : std_logic := '0';
    signal chaves   : std_logic_vector(9 downto 0) := (others => '0');
    signal botoes   : std_logic_vector(3 downto 0) := (others => '1');
    signal ledr     : std_logic_vector(9 downto 0);
    signal ledg     : std_logic_vector(7 downto 0);
    signal hex0, hex1, hex2, hex3 : std_logic_vector(6 downto 0);
    signal simulando : boolean := true;
begin
    u_dut : entity work.maquina_vendas_de1
        generic map (
            DEBOUNCE_CONTAGEM => 2,
            INDICACAO_CICLOS => 20
        )
        port map (
            CLOCK_50 => clock_50, chaves => chaves, botoes => botoes,
            LEDR => ledr, LEDG => ledg,
            display_centavos_unidade => hex0,
            display_centavos_dezena => hex1,
            display_unidade_reais => hex2,
            display_desligado => hex3
        );

    clock_driver : process
    begin
        while simulando loop
            clock_50 <= '0'; wait for CLK_PERIOD / 2;
            clock_50 <= '1'; wait for CLK_PERIOD / 2;
        end loop;
        wait;
    end process;

    stimulus : process
        procedure ciclos(n : natural) is
        begin
            for i in 1 to n loop
                wait until rising_edge(clock_50);
                wait for 1 ns;
            end loop;
        end procedure;

        procedure pressionar(constant indice : natural) is
        begin
            botoes(indice) <= '0'; ciclos(7);
            botoes(indice) <= '1'; ciclos(7);
        end procedure;

        procedure reset_placa is
        begin
            botoes <= (others => '1');
            botoes(0) <= '0'; ciclos(8);
            assert ledr = "0000000000" and ledg = "00000000"
                report "KEY0 nao limpou os LEDs" severity failure;
            assert hex0 = SEG_0_DE1 and hex1 = SEG_0_DE1 and hex2 = SEG_0_DE1
                report "Displays nao mostram 0 durante reset" severity failure;
            assert hex3 = "1111111" report "HEX desligado foi acionado" severity failure;
            botoes(0) <= '1'; ciclos(8);
        end procedure;

        procedure selecionar(
            constant produto : std_logic_vector(2 downto 0);
            constant mapa    : std_logic_vector(4 downto 0)
        ) is
        begin
            chaves(2 downto 0) <= produto;
            chaves(9 downto 5) <= mapa;
            ciclos(7);
            pressionar(1); -- KEY1 ativo em zero
        end procedure;

        procedure inserir(constant moeda : std_logic_vector(1 downto 0)) is
        begin
            chaves(4 downto 3) <= moeda;
            ciclos(7);
            pressionar(2); -- KEY2 ativo em zero
            chaves(4 downto 3) <= "00";
            ciclos(7);
        end procedure;
    begin
        reset_placa;

        -- Compra exata pela interface fisica: produto 001, R$ 1,00 + R$ 0,50.
        selecionar("001", "11111");
        inserir("11");
        assert hex2 = SEG_1_DE1 and hex1 = SEG_0_DE1 and hex0 = SEG_0_DE1
            report "Displays ativos em zero nao mostram R$ 1,00" severity failure;
        inserir("10");
        assert ledr(0) = '1' and ledg(6) = '1'
            report "LEDs fisicos nao indicaram produto" severity failure;
        assert ledr(1) = '0' and ledg(7) = '0'
            report "Compra exata indicou troco" severity failure;

        -- Compra com troco: produto 000, tres moedas de R$ 1,00.
        reset_placa;
        selecionar("000", "11111");
        inserir("11"); inserir("11"); inserir("11");
        assert ledr(0) = '1' and ledr(1) = '1' and ledg(6) = '1' and ledg(7) = '1'
            report "Produto/troco nao chegaram aos LEDs" severity failure;
        assert ledg(5 downto 0) = std_logic_vector(to_unsigned(2, 6))
            report "LEDG nao mostra troco binario 000010" severity failure;
        assert ledr(9 downto 6) = std_logic_vector(to_unsigned(2, 4))
            report "LEDR9..6 nao mostra o nibble do troco" severity failure;
        ciclos(25);
        assert ledr(1 downto 0) = "00" and ledg = "00000000"
            report "Retencao visual nao expirou" severity failure;

        -- Falta de estoque mapeada em SW9..SW5.
        reset_placa;
        selecionar("000", "11110");
        assert ledr(4) = '1' report "LEDR4 nao indicou falta de estoque" severity failure;

        -- Cancelamento fisico por KEY3 apos uma moeda.
        reset_placa;
        selecionar("011", "11111");
        inserir("11");
        pressionar(3);
        assert ledr(2) = '1' and ledr(3) = '1'
            report "KEY3 nao indicou devolucao e limpeza" severity failure;

        -- Chave de moeda sem pressionar KEY2.
        reset_placa;
        selecionar("011", "11111");
        chaves(4 downto 3) <= "01"; ciclos(10);
        assert ledr(5) = '1' report "LEDR5 nao indicou moeda sem validacao" severity failure;
        assert hex3 = "1111111" severity failure;

        report "PASSOU: prototipacao DE1 (SW, KEY ativos baixos, HEX e LEDs)" severity note;
        simulando <= false;
        wait;
    end process;
end architecture;
