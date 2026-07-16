library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_blocos_funcionais is
end entity;

architecture sim of tb_blocos_funcionais is
    type inteiros_8_t is array (0 to 7) of integer;
    constant PRECOS : inteiros_8_t := (10, 6, 3, 14, 8, 0, 0, 0);

    signal tipo       : std_logic_vector(2 downto 0) := (others => '0');
    signal estoque    : std_logic_vector(4 downto 0) := (others => '0');
    signal preco      : unsigned(3 downto 0);
    signal tem_estoque: std_logic;

    signal soma       : unsigned(5 downto 0) := (others => '0');
    signal preco_cmp  : unsigned(3 downto 0) := (others => '0');
    signal menor      : std_logic;
    signal igual      : std_logic;
    signal maior      : std_logic;
    signal maior_igual: std_logic;
    signal troco      : unsigned(5 downto 0);

    signal digito     : unsigned(3 downto 0) := (others => '0');
    signal segmentos  : std_logic_vector(6 downto 0);

    signal unidade          : unsigned(3 downto 0);
    signal centavos_dezena  : unsigned(3 downto 0);
    signal centavos_unidade : unsigned(3 downto 0);

    function seg_esperado(valor : integer) return std_logic_vector is
    begin
        case valor is
            when 0 => return "1111110";
            when 1 => return "0110000";
            when 2 => return "1101101";
            when 3 => return "1111001";
            when 4 => return "0110011";
            when 5 => return "1011011";
            when 6 => return "1011111";
            when 7 => return "1110000";
            when 8 => return "1111111";
            when 9 => return "1111011";
            when others => return "0000001";
        end case;
    end function;
begin
    u_preco : entity work.seletor_preco_produto
        port map (tipo_do_salgado => tipo, preco => preco);

    u_estoque : entity work.verificador_estoque_produto
        port map (tipo_do_salgado => tipo, estoque => estoque, tem_estoque => tem_estoque);

    u_comparador : entity work.comparador_pagamento_preco
        port map (
            soma => soma,
            preco => preco_cmp,
            soma_menor_preco => menor,
            soma_igual_preco => igual,
            soma_maior_preco => maior,
            soma_maior_ou_igual_preco => maior_igual,
            valor_troco => troco
        );

    u_decoder : entity work.decodificador_7_segmentos
        port map (digito => digito, segmentos => segmentos);

    u_display : entity work.conversor_valor_display
        port map (
            soma => soma,
            digito_unidade => unidade,
            digito_centavos_dezena => centavos_dezena,
            digito_centavos_unidade => centavos_unidade
        );

    stimulus : process
        variable esperado_estoque : std_logic;
        variable resto            : integer;
        variable centavos_i       : integer;
    begin
        -- Todos os 8 codigos de produto.
        for p in 0 to 7 loop
            tipo <= std_logic_vector(to_unsigned(p, tipo'length));
            wait for 1 ns;
            assert preco = to_unsigned(PRECOS(p), preco'length)
                report "Preco incorreto para produto " & integer'image(p)
                severity failure;
        end loop;

        -- Todas as 8 selecoes combinadas com os 32 mapas de estoque.
        for p in 0 to 7 loop
            for e in 0 to 31 loop
                tipo    <= std_logic_vector(to_unsigned(p, tipo'length));
                estoque <= std_logic_vector(to_unsigned(e, estoque'length));
                wait for 1 ns;
                if p <= 4 then
                    esperado_estoque := estoque(p);
                else
                    esperado_estoque := '0';
                end if;
                assert tem_estoque = esperado_estoque
                    report "Estoque incorreto: produto=" & integer'image(p) &
                           " mapa=" & integer'image(e)
                    severity failure;
            end loop;
        end loop;

        -- Dominio completo do comparador: 64 somas x 16 precos.
        for s in 0 to 63 loop
            for p in 0 to 15 loop
                soma      <= to_unsigned(s, soma'length);
                preco_cmp <= to_unsigned(p, preco_cmp'length);
                wait for 1 ns;
                assert (menor = '1') = (s < p) severity failure;
                assert (igual = '1') = (s = p) severity failure;
                assert (maior = '1') = (s > p) severity failure;
                assert (maior_igual = '1') = (s >= p) severity failure;
                if s > p then
                    assert troco = to_unsigned(s - p, troco'length)
                        report "Troco incorreto para soma=" & integer'image(s) &
                               " preco=" & integer'image(p)
                        severity failure;
                else
                    assert troco = to_unsigned(0, troco'length)
                        report "Troco deveria ser zero"
                        severity failure;
                end if;
            end loop;
        end loop;

        -- Todos os 16 valores aceitos pelo decoder (10..15 devem ser traco).
        for d in 0 to 15 loop
            digito <= to_unsigned(d, digito'length);
            wait for 1 ns;
            assert segmentos = seg_esperado(d)
                report "Decoder incorreto para digito " & integer'image(d)
                severity failure;
        end loop;

        -- Todos os 64 valores representaveis pelo acumulador.
        for s in 0 to 63 loop
            soma <= to_unsigned(s, soma'length);
            wait for 1 ns;
            resto := s mod 4;
            centavos_i := resto * 25;
            assert unidade = to_unsigned(s / 4, unidade'length)
                report "Unidade incorreta para soma " & integer'image(s)
                severity failure;
            assert centavos_dezena = to_unsigned(centavos_i / 10, centavos_dezena'length)
                severity failure;
            assert centavos_unidade = to_unsigned(centavos_i mod 10, centavos_unidade'length)
                severity failure;
        end loop;

        report "PASSOU: blocos combinacionais (1368 combinacoes principais)" severity note;
        wait;
    end process;
end architecture;
