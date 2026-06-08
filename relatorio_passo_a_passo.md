# Projeto VHDL: Maquina de Vender Salgados

## 1. Objetivo

Este trabalho implementa em VHDL uma maquina de vender salgados para a placa Altera DE1 com FPGA Cyclone II EP2C20F484C7. A maquina permite escolher um produto, verificar estoque, receber moedas, rejeitar moedas invalidas, somar o valor depositado, exibir o valor nos displays de 7 segmentos, permitir desistencia, devolver moedas e liberar o salgado quando o pagamento for suficiente.

Os valores monetarios foram representados em unidades de 25 centavos. Assim, R$ 0,25 equivale a 1 unidade interna, R$ 0,50 equivale a 2 unidades e R$ 1,00 equivale a 4 unidades. Essa escolha simplifica a soma e a comparacao de pagamento.

## 2. Produtos e codificacao

Os produtos foram codificados com 3 bits no sinal `tipo_do_salgado`.

| Codigo | Produto | Preco real | Preco interno |
|---|---|---:|---:|
| 000 | Batata frita grande | R$ 2,50 | 10 |
| 001 | Batata frita media | R$ 1,50 | 6 |
| 010 | Batata frita pequena | R$ 0,75 | 3 |
| 011 | Tortilha grande | R$ 3,50 | 14 |
| 100 | Tortilha pequena | R$ 2,00 | 8 |

Os codigos `101`, `110` e `111` nao sao usados e resultam em preco zero.

## 3. Moedas

As moedas sao codificadas com 2 bits no sinal `moeda_in`.

| Codigo | Moeda | Valor interno |
|---|---|---:|
| 00 | Nenhuma moeda | 0 |
| 01 | R$ 0,25 | 1 |
| 10 | R$ 0,50 | 2 |
| 11 | R$ 1,00 | 4 |

O sinal `moeda_valida` indica se a moeda deve ser aceita. Quando `moeda_valida = 0`, a maquina nao soma a moeda e ativa a saida `moeda_rejeitada`.

## 4. Estoque

O estoque usa 5 bits, um bit para cada produto.

| Bit | Produto |
|---|---|
| estoque(0) | Batata frita grande |
| estoque(1) | Batata frita media |
| estoque(2) | Batata frita pequena |
| estoque(3) | Tortilha grande |
| estoque(4) | Tortilha pequena |

Valor `1` significa que ha estoque. Valor `0` significa que o produto esta indisponivel.

## 5. Arquivos do projeto

O projeto foi dividido em modulos pequenos para facilitar teste, manutencao e apresentacao.

| Arquivo | Funcao |
|---|---|
| `seletor_preco.vhd` | Converte o tipo do salgado no preco interno |
| `verificador_estoque.vhd` | Verifica se o produto escolhido esta disponivel |
| `somador_moedas.vhd` | Soma moedas validas e limpa a soma quando necessario |
| `comparador_pagamento.vhd` | Compara soma e preco e calcula o troco |
| `conversor_display.vhd` | Converte a soma interna em digitos decimais para os displays |
| `decoder_7seg.vhd` | Converte digitos em sinais para display de 7 segmentos |
| `controle.vhd` | Implementa a maquina de estados |
| `top_level.vhd` | Integra todos os modulos principais |
| `debounce_entrada.vhd` | Sincroniza e filtra entradas vindas de botoes/chaves |
| `de1_top.vhd` | Adapta o projeto aos nomes e niveis logicos da placa DE1 |
| `tb_top_level.vhd` | Testbench para simulacao funcional |

## 6. Funcionamento da maquina de estados

A unidade de controle foi implementada no arquivo `controle.vhd`. Os estados internos receberam prefixo `ST_` para evitar conflito de nomes com saidas do circuito, ja que VHDL nao diferencia maiusculas e minusculas.

Estados usados:

- `ST_INICIO`: estado inicial, limpa a soma.
- `ST_ESCOLHA`: espera o usuario escolher um produto.
- `ST_VERIFICA_ESTOQUE`: verifica o bit de estoque correspondente ao produto.
- `ST_SEM_ESTOQUE`: ativa aviso de falta de estoque e volta para escolha.
- `ST_RECEBE_MOEDAS`: habilita a soma das moedas.
- `ST_DEVOLVE_MOEDAS`: devolve moedas e limpa a soma quando ha desistencia.
- `ST_LIBERA_SALGADO`: libera o produto comprado.
- `ST_LIBERA_TROCO`: libera troco quando a soma passa do preco.
- `ST_FINALIZA`: limpa a soma e prepara nova compra.

Fluxo resumido:

1. Ao resetar, a maquina vai para `ST_INICIO`.
2. Depois vai para `ST_ESCOLHA`.
3. Quando `produto_selecionado = 1`, verifica o estoque.
4. Se nao houver estoque, ativa `aviso_sem_estoque`.
5. Se houver estoque, entra no estado de recebimento de moedas.
6. Enquanto a soma for menor que o preco, continua recebendo moedas.
7. Se o usuario desistir, ativa `libera_todas_as_moedas` e limpa a soma.
8. Se a soma for suficiente, ativa `libera_salgado`.
9. Se a soma for maior que o preco, ativa tambem `libera_troco`.
10. Ao final, limpa a soma e volta para a escolha.

## 7. Calculo do troco

O arquivo `comparador_pagamento.vhd` compara a soma acumulada com o preco. Alem dos sinais de comparacao, ele gera `valor_troco`.

O troco tambem usa unidades internas de 25 centavos. Por exemplo:

- Se o preco for 10 unidades, o produto custa R$ 2,50.
- Se o usuario pagar 12 unidades, ele pagou R$ 3,00.
- O troco sera 2 unidades, ou seja, R$ 0,50.

Quando a soma nao e maior que o preco, `valor_troco` fica zerado.

## 8. Displays de 7 segmentos

O valor depositado e mostrado em tres displays. No VHDL, as portas receberam nomes descritivos:

- `display_unidade_reais`: parte inteira em reais, ligado fisicamente ao HEX2 da DE1.
- `display_centavos_dezena`: dezena dos centavos, ligado fisicamente ao HEX1 da DE1.
- `display_centavos_unidade`: unidade dos centavos, ligado fisicamente ao HEX0 da DE1.

Exemplos:

| Soma interna | Valor real | HEX2 | HEX1 | HEX0 |
|---:|---:|---:|---:|---:|
| 1 | R$ 0,25 | 0 | 2 | 5 |
| 2 | R$ 0,50 | 0 | 5 | 0 |
| 3 | R$ 0,75 | 0 | 7 | 5 |
| 4 | R$ 1,00 | 1 | 0 | 0 |
| 10 | R$ 2,50 | 2 | 5 | 0 |

Na DE1, os displays de 7 segmentos sao ativos em nivel baixo. Por isso o arquivo `de1_top.vhd` inverte as saidas vindas do decoder antes de ligar em `HEX0`, `HEX1` e `HEX2`.

## 9. Adaptacao para a placa DE1

O arquivo `de1_top.vhd` foi criado para facilitar o uso na placa. Ele usa nomes iguais aos do manual da DE1:

- `CLOCK_50`: clock de 50 MHz.
- `chaves[9..0]`: chaves deslizantes da placa, fisicamente ligadas aos SW da DE1.
- `botoes[3..0]`: botoes da placa, fisicamente ligados aos KEY da DE1.
- `LEDR[9..0]`: LEDs vermelhos.
- `LEDG[7..0]`: LEDs verdes.
- `display_centavos_unidade`, `display_centavos_dezena`, `display_unidade_reais`, `display_desligado`: displays de 7 segmentos.

Os botoes da DE1 sao ativos em nivel baixo. Isso significa que, quando o botao esta solto, o valor e `1`; quando pressionado, o valor e `0`. O `de1_top.vhd` corrige isso usando `not botoes(n)` antes de enviar os sinais ao projeto principal.

## 10. Mapeamento de entradas na DE1

Uso proposto para testar o projeto na placa:

| Recurso da DE1 | Sinal do projeto | Funcao |
|---|---|---|
| `chaves[2..0]` | `tipo_do_salgado` | Escolha do produto |
| `chaves[4..3]` | `moeda_in` | Codigo da moeda |
| `chaves[9..5]` | `estoque` | Bits de estoque dos produtos |
| `botoes[0]` | `reset` | Reinicia a maquina |
| `botoes[1]` | `produto_selecionado` | Confirma produto |
| `botoes[2]` | `moeda_valida` | Insere moeda valida |
| `botoes[3]` | `desistir` | Cancela a compra |

Uso das saidas:

| Recurso da DE1 | Funcao |
|---|---|
| `display_unidade_reais` | Unidade em reais |
| `display_centavos_dezena` | Dezena dos centavos |
| `display_centavos_unidade` | Unidade dos centavos |
| `LEDR[0]` | `libera_salgado` |
| `LEDR[1]` | `libera_troco` |
| `LEDR[2]` | `libera_todas_as_moedas` |
| `LEDR[3]` | `limpa_soma` |
| `LEDR[4]` | `aviso_sem_estoque` |
| `LEDR[5]` | `moeda_rejeitada` |
| `LEDR[9..6]` | Parte baixa do valor do troco |
| `LEDG[5..0]` | Valor completo do troco |

## 11. Passo a passo no Quartus II

1. Abrir o Quartus II 13.0sp1.
2. Criar um projeto novo em `File > New Project Wizard`.
3. Escolher a pasta do projeto.
4. Definir a entidade principal como `de1_top`.
5. Escolher a familia `Cyclone II`.
6. Escolher o dispositivo `EP2C20F484C7`.
7. Adicionar os arquivos VHDL do projeto, exceto o testbench para sintese.
8. Compilar em `Processing > Start Compilation`.
9. Abrir `Assignments > Pin Planner`.
10. Atribuir os pinos da DE1 conforme o manual.
11. Usar o padrao eletrico `3.3-V LVTTL`.
12. Compilar novamente.
13. Abrir `Tools > Programmer`.
14. Selecionar `USB-Blaster` em `Hardware Setup`.
15. Adicionar o arquivo `.sof` gerado na pasta `output_files`.
16. Marcar `Program/Configure`.
17. Clicar em `Start` para gravar na FPGA.

## 12. Teste funcional sugerido na placa

Teste de compra exata:

1. Pressionar `botoes[0]` para reset.
2. Colocar `chaves[9..5] = 11111` para indicar que todos os produtos tem estoque.
3. Colocar `chaves[2..0] = 001` para escolher batata frita media, preco R$ 1,50.
4. Pressionar `botoes[1]` para confirmar o produto.
5. Colocar `chaves[4..3] = 11`, moeda de R$ 1,00.
6. Pressionar `botoes[2]` para inserir a moeda.
7. Colocar `chaves[4..3] = 10`, moeda de R$ 0,50.
8. Pressionar `botoes[2]` novamente.
9. O display deve mostrar `1.50`.
10. O LED de `libera_salgado` deve acender.
11. O LED de `libera_troco` nao deve acender.

Teste com troco:

1. Pressionar `botoes[0]` para reset.
2. Colocar `chaves[9..5] = 11111`.
3. Colocar `chaves[2..0] = 000`, batata frita grande, preco R$ 2,50.
4. Pressionar `botoes[1]`.
5. Inserir tres moedas de R$ 1,00 usando `chaves[4..3] = 11` e `botoes[2]`.
6. O valor pago sera R$ 3,00.
7. O LED de `libera_salgado` deve acender.
8. O LED de `libera_troco` deve acender.
9. `valor_troco` deve indicar 2 unidades internas, equivalente a R$ 0,50.

Teste sem estoque:

1. Pressionar `botoes[0]` para reset.
2. Colocar `chaves[2..0] = 000`.
3. Colocar `chaves[5] = 0`, deixando sem estoque o produto de codigo `000`.
4. Pressionar `botoes[1]`.
5. O LED `aviso_sem_estoque` deve acender rapidamente.

Teste de desistencia:

1. Escolher um produto com estoque.
2. Inserir uma moeda.
3. Pressionar `botoes[3]`.
4. O LED `libera_todas_as_moedas` deve acender.
5. A soma deve ser limpa.

## 13. Simulacao

O arquivo `tb_top_level.vhd` e o testbench do projeto. Ele instancia o `top_level` com `DEBOUNCE_CONTAGEM => 2`, para a simulacao rodar rapido. O testbench verifica automaticamente:

- produto sem estoque;
- moedas de R$ 0,25, R$ 0,50 e R$ 1,00;
- exibicao dos centavos em dois digitos;
- moeda invalida;
- desistencia;
- compra exata;
- compra com troco;
- reset.

Ordem de compilacao recomendada no GHDL:

```text
ghdl -a --std=08 debounce_entrada.vhd
ghdl -a --std=08 seletor_preco.vhd
ghdl -a --std=08 verificador_estoque.vhd
ghdl -a --std=08 somador_moedas.vhd
ghdl -a --std=08 comparador_pagamento.vhd
ghdl -a --std=08 conversor_display.vhd
ghdl -a --std=08 decoder_7seg.vhd
ghdl -a --std=08 controle.vhd
ghdl -a --std=08 top_level.vhd
ghdl -a --std=08 tb_top_level.vhd
ghdl -e --std=08 tb_top_level
ghdl -r --std=08 tb_top_level --stop-time=10us
```

Se todos os testes passarem, o testbench imprime a mensagem:

```text
Todos os testes do top_level passaram
```

## 14. Observacoes importantes

1. Nao compilar os arquivos antigos `design.vhdl` e `verificador_estoque.vhdl`, pois eles podem duplicar entidades ja existentes.
2. Para gravar na placa, usar `de1_top` como top-level entity.
3. Para simulacao, usar `tb_top_level`.
4. Os displays da DE1 sao ativos em nivel baixo; a inversao ja foi tratada em `de1_top.vhd`.
5. Os botoes fisicos da DE1 sao ativos em nivel baixo; a inversao ja foi tratada em `de1_top.vhd`.
6. As chaves fisicas da DE1 sao usadas como entradas de nivel.
7. O projeto usa debounce para reduzir problemas praticos ao pressionar botoes.

## 15. Conclusao

O projeto implementa a maquina de vender salgados conforme a especificacao: seleciona produto, verifica estoque, recebe moedas, rejeita entradas invalidas, soma o valor depositado, exibe o total em displays, permite desistencia, libera o produto e sinaliza troco quando necessario.

A divisao em modulos torna o circuito mais facil de explicar e testar. O arquivo `de1_top.vhd` permite levar o projeto para a placa DE1 com menos risco de erro, pois adapta os sinais do projeto aos recursos fisicos da placa.
