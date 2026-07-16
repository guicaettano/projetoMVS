library ieee;
use ieee.std_logic_1164.all;

entity tb_filtro_debounce is
end entity;

architecture sim of tb_filtro_debounce is
    constant CLK_PERIOD : time := 20 ns;
    signal clk           : std_logic := '0';
    signal simulando     : boolean := true;
    signal entrada       : std_logic := '0';
    signal saida         : std_logic;
begin
    u_dut : entity work.filtro_debounce
        generic map (CONTAGEM_MAX => 3)
        port map (clk => clk, entrada_bruta => entrada, saida_limpa => saida);

    clock_driver : process
    begin
        while simulando loop
            clk <= '0'; wait for CLK_PERIOD / 2;
            clk <= '1'; wait for CLK_PERIOD / 2;
        end loop;
        wait;
    end process;

    stimulus : process
        procedure ciclos(n : natural) is
        begin
            for i in 1 to n loop
                wait until rising_edge(clk);
                wait for 1 ns;
            end loop;
        end procedure;
    begin
        ciclos(3);
        assert saida = '0' severity failure;

        -- Pulso curto e ruido alternado nao podem atravessar o debounce.
        entrada <= '1'; ciclos(2);
        entrada <= '0'; ciclos(7);
        assert saida = '0' report "Pulso curto atravessou o debounce" severity failure;

        for i in 1 to 5 loop
            entrada <= '1'; ciclos(1);
            entrada <= '0'; ciclos(1);
        end loop;
        ciclos(7);
        assert saida = '0' report "Bounce alternado foi aceito" severity failure;

        -- Nivel estavel deve ser aceito nos dois sentidos.
        entrada <= '1';
        ciclos(9);
        assert saida = '1' report "Nivel alto estavel nao foi aceito" severity failure;

        entrada <= '0';
        ciclos(3);
        assert saida = '1' report "Saida mudou antes do tempo de estabilidade" severity failure;
        ciclos(6);
        assert saida = '0' report "Nivel baixo estavel nao foi aceito" severity failure;

        report "PASSOU: sincronizacao e debounce, incluindo ruido e bordas" severity note;
        simulando <= false;
        wait;
    end process;
end architecture;
