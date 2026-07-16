# Projeto MVS — Máquina de Vender Salgados na DE1

Versão organizada para apresentação da disciplina de Circuitos Digitais. O
sistema foi escrito em VHDL para a placa Altera DE1 com FPGA Cyclone II
`EP2C20F484C7`.

## O que o circuito faz

1. O usuário escolhe um dos cinco produtos.
2. A máquina verifica o bit de estoque correspondente.
3. Moedas de R$ 0,25, R$ 0,50 e R$ 1,00 são acumuladas.
4. Quando o pagamento atinge o preço, o produto é liberado.
5. Se o pagamento for maior, o troco é calculado e mostrado nos LEDs.
6. O usuário pode cancelar antes de concluir a compra.

Os valores monetários são armazenados em unidades de R$ 0,25. Assim, o valor
interno `4` representa R$ 1,00.

## Estrutura simples

```text
projetoCD/
├── codigo_fonte/       módulos VHDL numerados na ordem de leitura
├── testes/             seis testbenches automáticos e o executor
├── documentacao/       roteiro da apresentação e guia da placa
├── projetoCD.qpf       projeto do Quartus
├── projetoCD.qsf       dispositivo, fontes e pinagem da DE1
└── restricoes_tempo.sdc clock de 50 MHz
```

A entidade principal é `maquina_vendas_de1`, no arquivo
`codigo_fonte/10_maquina_vendas_de1.vhd`.

## Controles da placa

| Recurso | Função |
|---|---|
| `SW2..SW0` | Código do produto |
| `SW4..SW3` | Código da moeda |
| `SW9..SW5` | Disponibilidade dos cinco produtos |
| `KEY0` | Reset |
| `KEY1` | Confirmar produto |
| `KEY2` | Inserir/validar moeda |
| `KEY3` | Cancelar compra |

Os botões `KEY` e os displays são ativos em nível baixo. Essa adaptação está
concentrada no módulo `maquina_vendas_de1`.

## Produtos

| Código | Preço | Valor interno |
|---|---:|---:|
| `000` | R$ 2,50 | 10 |
| `001` | R$ 1,50 | 6 |
| `010` | R$ 0,75 | 3 |
| `011` | R$ 3,50 | 14 |
| `100` | R$ 2,00 | 8 |

Os códigos `101`, `110` e `111` são inválidos.

## Moedas

| Código | Valor | Incremento interno |
|---|---:|---:|
| `00` | Nenhuma | 0 |
| `01` | R$ 0,25 | 1 |
| `10` | R$ 0,50 | 2 |
| `11` | R$ 1,00 | 4 |

## Abrir e programar no Quartus

1. Abra `projetoCD.qpf` no Quartus II 13.0sp1.
2. Confirme a revisão `projetoCD` e a entidade `maquina_vendas_de1`.
3. Execute `Processing > Start Compilation`.
4. No Programmer, carregue `saida_quartus/projetoCD.sof`.
5. Programe a placa e pressione `KEY0`.

## Executar todos os testes

No PowerShell, dentro desta pasta:

```powershell
.\testes\executar_testes.ps1
```

A suíte cobre exaustivamente os domínios finitos dos blocos, todos os produtos,
estoques, moedas, estados da máquina e a polaridade física da DE1.

## Para a apresentação

Consulte [documentacao/ROTEIRO_APRESENTACAO.md](documentacao/ROTEIRO_APRESENTACAO.md)
e [documentacao/GUIA_TESTE_NA_PLACA.md](documentacao/GUIA_TESTE_NA_PLACA.md).
