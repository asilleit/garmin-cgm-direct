# Garmin CGM Direct

Data Field Connect IQ para o Garmin fēnix 6X Pro (`fenix6xpro`).

## Estado atual

Este primeiro protótipo é funcional no simulador com dados **DEMO** simulados.
Não recebe nem declara compatibilidade com qualquer CGM real. Não existem
UUIDs, autenticação ou parsing de protocolo BLE implementados. A consulta por
NFC não é suportada pelo Connect IQ público do dispositivo.

## Executar

Pré-requisitos: SDK Garmin Connect IQ, Java 17 e chave de desenvolvimento.

```cmd
build.cmd
```

O build gera:

- `bin\Garmin-CGM-Direct-fenix6xpro.prg`
- `bin\Garmin-CGM-Direct-fenix6xpro.iq`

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
