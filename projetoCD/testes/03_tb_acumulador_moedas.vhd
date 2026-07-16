library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_acumulador_moedas is
end entity;

architecture sim of tb_acumulador_moedas is
    constant CLK_PERIOD : time := 20 ns;
    signal clk           : std_logic := '0';
    signal simulando     : boolean := true;
    signal reset         : std_logic := '0';
    signal limpa         : std_logic := '0';
    signal habilita      : std_logic := '1';
    signal moeda         : std_logic_vector(1 downto 0) := "00";
    signal valida        : std_logic := '0';
    signal soma          : unsigned(5 downto 0);
begin
    u_dut : entity work.acumulador_moedas
        port map (
            clk => clk, reset => reset, limpa_soma => limpa,
            habilita_soma => habilita, moeda_in => moeda,
            moeda_valida => valida, soma => soma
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

        procedure inserir(constant codigo : std_logic_vector(1 downto 0)) is
        begin
            moeda  <= codigo;
            valida <= '1';
            borda;
            valida <= '0';
            borda;
        end procedure;
    begin
        reset <= '1';
        wait for 1 ns;
        assert soma = 0 report "Reset assincrono nao limpou a soma" severity failure;
        reset <= '0';
        borda;

        inserir("00"); assert soma = 0 severity failure;
        inserir("01"); assert soma = 1 report "Moeda de 25 centavos incorreta" severity failure;
        inserir("10"); assert soma = 3 report "Moeda de 50 centavos incorreta" severity failure;
        inserir("11"); assert soma = 7 report "Moeda de 1 real incorreta" severity failure;

        -- Botao mantido pressionado deve produzir uma unica soma.
        moeda <= "11"; valida <= '1';
        borda;
        assert soma = 11 severity failure;
        for i in 1 to 6 loop borda; end loop;
        assert soma = 11 report "Moeda foi contada mais de uma vez com validacao mantida" severity failure;
        valida <= '0'; borda;

        -- Entrada durante desabilitacao nao soma, nem ao habilitar ainda pressionada.
        habilita <= '0'; moeda <= "10"; valida <= '1'; borda;
        habilita <= '1'; borda;
        assert soma = 11 report "Somador contou entrada desabilitada" severity failure;
        valida <= '0'; borda;
        inserir("10");
        assert soma = 13 severity failure;

        -- Limpeza tem prioridade sobre uma moeda simultanea.
        limpa <= '1'; moeda <= "11"; valida <= '1'; borda;
        limpa <= '0'; valida <= '0'; borda;
        assert soma = 0 report "limpa_soma nao teve prioridade" severity failure;

        -- Dominio completo do registrador: aritmetica modular de 6 bits.
        for i in 1 to 16 loop
            inserir("11");
        end loop;
        assert soma = 0 report "Overflow de 6 bits nao foi modular" severity failure;

        reset <= '1'; wait for 1 ns;
        assert soma = 0 severity failure;
        reset <= '0';

        report "PASSOU: somador, codigos, borda unica, prioridades e overflow" severity note;
        simulando <= false;
        wait;
    end process;
end architecture;
