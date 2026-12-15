# Garmin CGM Direct

Data Field Connect IQ para as famílias Garmin fēnix 6 e 7.

## Estado atual

Este primeiro protótipo é funcional no simulador com dados **DEMO** simulados.
Não recebe nem declara compatibilidade com qualquer CGM real. Implementa o
perfil BLE padrão CGM apenas para periféricos de teste `CGMTEST*`, não o protocolo
do Libre 3 Plus. A consulta por
NFC não é suportada pelo Connect IQ público do dispositivo.

## Compatibilidade

O manifest declara 13 produtos: fēnix 6, 6 Pro, 6S, 6S Pro, 6X Pro,
7, 7 Pro, 7 Pro sem Wi-Fi, 7S, 7S Pro, 7X, 7X Pro e 7X Pro sem Wi-Fi.
A Garmin associa variantes Solar/Sapphire e alguns quatix/tactix/Enduro aos
mesmos produtos; a lista final é apresentada pela loja.

Todos estes produtos estão na lista da API BLE da Garmin. A compilação do
pacote verifica todos os produtos declarados. Isto não substitui testes de
layout, bateria ou BLE em cada relógio físico, nem confirma compatibilidade
com um sensor médico.

## Executar

Pré-requisitos: SDK Garmin Connect IQ, Java 17 e chave de desenvolvimento.

```cmd
build.cmd
```

O build gera:

- `bin\Garmin-CGM-Direct-fenix6xpro.prg`
- `bin\Garmin-CGM-Direct.iq` (release para todos os produtos do manifest)

Para gerar o programa de outro relógio, usando a mesma política por processo
do comando de build existente:
`powershell -NoProfile -ExecutionPolicy Bypass -File .\build.ps1 -Device fenix6spro`.

Validação 0.3.1: programa `fenix6spro` compilado; exportação release concluída
com `33 OUT OF 33 DEVICES BUILT` (inclui variantes agrupadas pelo SDK).
Sem validação física nos relógios adicionais.

No PowerShell:

```powershell
$env:PATH = "$PWD\tools\jdk-17\bin;$env:PATH"
$sdk = (Get-Content "$env:APPDATA\Garmin\ConnectIQ\current-sdk.cfg" -Raw).Trim()
& "$sdk\bin\monkeydo.bat" "$PWD\bin\Garmin-CGM-Direct-fenix6xpro.prg" fenix6xpro
```

## Unidade

A app mostra mg/dL por defeito. Pode alternar para mmol/L pelo menu de
definições do Data Field. Conversão: mmol/L = mg/dL / 18.0182, arredondada
a uma casa decimal. Conversão inversa equivalente não é aplicada aos dados
internos, que são sempre mantidos em mg/dL.

## Segurança

O Data Field é visualização suplementar. Não fornece alarmes médicos,
recomendações terapêuticas ou decisões de tratamento. Leituras antigas e
inválidas são identificadas e nunca são convertidas em glicose atual.

## Rastreabilidade

- Requisitos completos: [REQUIREMENTS.md](REQUIREMENTS.md)
- Arquitetura: [docs/architecture.md](docs/architecture.md)
- Viabilidade BLE: [docs/protocol-feasibility.md](docs/protocol-feasibility.md)
- Configuração no simulador: [docs/setup-and-simulator.md](docs/setup-and-simulator.md)
- Plano de hardware: [docs/hardware-test-plan.md](docs/hardware-test-plan.md)
- Privacidade: [docs/privacy-and-safety.md](docs/privacy-and-safety.md)
- Publicação: [docs/publishing.md](docs/publishing.md)
- Texto da loja: [docs/store-listing.md](docs/store-listing.md)
- Política de privacidade: [docs/privacy-policy.md](docs/privacy-policy.md)
- Testes: [tests/test-cases.md](tests/test-cases.md)
