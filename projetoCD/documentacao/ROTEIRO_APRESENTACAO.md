# Roteiro de apresentação — quatro integrantes

## Integrante 1 — visão geral e placa

- Apresentar o objetivo da máquina de vendas.
- Mostrar `10_maquina_vendas_de1.vhd`.
- Explicar a ligação entre `SW`, `KEY`, LEDs e displays.
- Destacar que os botões e displays da DE1 são ativos em nível baixo.

Frase sugerida:

> A entidade externa adapta os sinais físicos da DE1 e entrega entradas já
> tratadas ao sistema interno.

## Integrante 2 — caminho de dados

Mostrar os arquivos `02` a `05`:

- seleção do preço;
- consulta do estoque;
- acumulação das moedas;
- comparação entre pagamento e preço.

Explicar que cada unidade monetária vale R$ 0,25 e que o acumulador conta uma
moeda somente na borda de validação.

## Integrante 3 — controle e displays

- Mostrar `06_controle_maquina_estados.vhd`.
- Explicar os estados escolha, estoque, moedas, devolução, produto e troco.
- Mostrar rapidamente os arquivos `07` e `08`.

Fluxo resumido:

```text
INICIO -> ESCOLHA -> VERIFICA_ESTOQUE
                       | sem estoque -> SEM_ESTOQUE
                       | com estoque -> RECEBE_MOEDAS
                                            | cancelar -> DEVOLVE_MOEDAS
                                            | suficiente -> LIBERA_SALGADO
                                                               | maior -> LIBERA_TROCO
                                                               | exato -> FINALIZA
```

## Integrante 4 — testes e prototipação

- Mostrar `05_tb_sistema_maquina_vendas.vhd` e
  `06_tb_maquina_vendas_de1.vhd`.
- Informar que os seis testbenches passaram.
- Fazer a compra exata e a compra com troco na placa.
- Se houver tempo, demonstrar falta de estoque ou cancelamento.

## Ordem dos arquivos ao mostrar o código

1. `10_maquina_vendas_de1.vhd`: interface física.
2. `09_sistema_maquina_vendas.vhd`: ligação dos módulos.
3. `06_controle_maquina_estados.vhd`: decisões da máquina.
4. `04_acumulador_moedas.vhd`: memória do pagamento.
5. `05_comparador_pagamento_preco.vhd`: decisão e troco.
6. Um testbench para comprovar a validação.

Não é necessário ler cada linha. Mostrem a responsabilidade, as entradas, as
saídas e uma parte importante de cada módulo.
