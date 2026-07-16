$ErrorActionPreference = "Stop"

$raizProjeto = Split-Path -Parent $PSScriptRoot
$bibliotecaTemporaria = Join-Path $PSScriptRoot ".modelsim_work"

$fontes = @(
    "codigo_fonte\01_filtro_debounce.vhd",
    "codigo_fonte\02_seletor_preco_produto.vhd",
    "codigo_fonte\03_verificador_estoque_produto.vhd",
    "codigo_fonte\04_acumulador_moedas.vhd",
    "codigo_fonte\05_comparador_pagamento_preco.vhd",
    "codigo_fonte\06_controle_maquina_estados.vhd",
    "codigo_fonte\07_conversor_valor_display.vhd",
    "codigo_fonte\08_decodificador_7_segmentos.vhd",
    "codigo_fonte\09_sistema_maquina_vendas.vhd",
    "codigo_fonte\10_maquina_vendas_de1.vhd"
)

$testes = @(
    @{ Arquivo = "01_tb_blocos_funcionais.vhd"; Entidade = "tb_blocos_funcionais" },
    @{ Arquivo = "02_tb_filtro_debounce.vhd"; Entidade = "tb_filtro_debounce" },
    @{ Arquivo = "03_tb_acumulador_moedas.vhd"; Entidade = "tb_acumulador_moedas" },
    @{ Arquivo = "04_tb_controle_maquina_estados.vhd"; Entidade = "tb_controle_maquina_estados" },
    @{ Arquivo = "05_tb_sistema_maquina_vendas.vhd"; Entidade = "tb_sistema_maquina_vendas" },
    @{ Arquivo = "06_tb_maquina_vendas_de1.vhd"; Entidade = "tb_maquina_vendas_de1" }
)

foreach ($ferramenta in @("vlib", "vcom", "vsim")) {
    if (-not (Get-Command $ferramenta -ErrorAction SilentlyContinue)) {
        throw "ModelSim nao encontrado: '$ferramenta' ausente do PATH."
    }
}

if (Test-Path -LiteralPath $bibliotecaTemporaria) {
    Remove-Item -LiteralPath $bibliotecaTemporaria -Recurse -Force
}
New-Item -ItemType Directory -Path $bibliotecaTemporaria | Out-Null

Push-Location $bibliotecaTemporaria
try {
    & vlib work
    if ($LASTEXITCODE -ne 0) { throw "Falha ao criar a biblioteca work." }

    foreach ($fonte in $fontes) {
        & vcom -2008 -work work (Join-Path $raizProjeto $fonte)
        if ($LASTEXITCODE -ne 0) { throw "Falha ao compilar $fonte." }
    }

    foreach ($teste in $testes) {
        & vcom -2008 -work work (Join-Path $PSScriptRoot $teste.Arquivo)
        if ($LASTEXITCODE -ne 0) { throw "Falha ao compilar $($teste.Arquivo)." }
    }

    foreach ($teste in $testes) {
        Write-Host "`n=== $($teste.Entidade) ===" -ForegroundColor Cyan
        & vsim -c -onfinish exit ("work." + $teste.Entidade) -do `
            "onerror {quit -code 1}; onbreak {quit -code 1}; run -all; quit -code 0"
        if ($LASTEXITCODE -ne 0) { throw "Teste falhou: $($teste.Entidade)." }
    }
}
finally {
    Pop-Location
}

Write-Host "`nTODOS OS TESTES PASSARAM." -ForegroundColor Green
