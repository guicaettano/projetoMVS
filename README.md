# Projeto MVS - Maquina de Vender Salgados

Projeto em VHDL de uma maquina de vender salgados para a placa Altera DE1.

## Top-level para a placa

Use `de1_top` como entidade principal no Quartus.

Projeto Quartus:

```text
projetoVHDL.qpf
top_level.qsf
```

Dispositivo usado:

```text
Cyclone II - EP2C20F484C7
```

## Arquivos principais

```text
de1_top.vhd
top_level.vhd
controle.vhd
seletor_preco.vhd
verificador_estoque.vhd
somador_moedas.vhd
comparador_pagamento.vhd
conversor_display.vhd
decoder_7seg.vhd
debounce_entrada.vhd
tb_top_level.vhd
```

## Uso na DE1

```text
chaves[2..0]  -> tipo do salgado
chaves[4..3]  -> moeda
chaves[9..5]  -> estoque
botoes[0]     -> reset
botoes[1]     -> confirmar produto
botoes[2]     -> inserir moeda valida
botoes[3]     -> desistir
```

Displays:

```text
display_unidade_reais
display_centavos_dezena
display_centavos_unidade
```

## Documentacao

O arquivo `relatorio_passo_a_passo.pdf` explica o projeto passo a passo.
