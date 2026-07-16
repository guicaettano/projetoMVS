# Guia rápido de prototipação na DE1

## Antes de apresentar

- Abra e compile `projetoCD.qpf`.
- Programe `saida_quartus/projetoCD.sof`.
- Confirme que todos os botões estão soltos.
- Pressione e solte `KEY0` antes de cada cenário.
- Configure as chaves antes de pressionar o botão correspondente.
- Solte totalmente `KEY2` entre duas moedas.

## Compra exata — R$ 1,50

1. `SW9..SW5 = 11111`.
2. `SW2..SW0 = 001`.
3. Pressione e solte `KEY1`.
4. `SW4..SW3 = 11`; pressione e solte `KEY2`.
5. O display deve mostrar R$ 1,00.
6. `SW4..SW3 = 10`; pressione e solte `KEY2`.
7. `LEDR0` e `LEDG6` indicam produto liberado.
8. Os LEDs de troco não devem acender.

## Compra com troco — R$ 2,50 pagos com R$ 3,00

1. Reset, estoque `11111` e produto `000`.
2. Selecione moeda `11`.
3. Pressione e solte `KEY2` três vezes.
4. Os LEDs de produto e troco acendem.
5. `LEDG5..LEDG0` mostra `000010`, equivalente a R$ 0,50.

## Produto sem estoque

1. Reset.
2. `SW9..SW5 = 11110` e produto `000`.
3. Pressione e solte `KEY1`.
4. `LEDR4` indica falta de estoque.

## Cancelamento

1. Inicie uma compra com estoque.
2. Insira uma moeda.
3. Pressione e solte `KEY3`.
4. `LEDR2` indica devolução e `LEDR3` indica limpeza.

## Comportamentos que não são defeitos

- `LEDR3` pode permanecer visível por cerca de um segundo após o reset.
- `LEDR5` indica que há um código de moeda nas chaves sem validação por `KEY2`.
- O estoque é disponibilidade externa; ele não é decrementado após a venda.
