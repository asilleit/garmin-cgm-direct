# Changelog

## Next

- Implementado pipeline BLE assíncrono para periférico de teste com nome `CGMTEST*`.
- Estados de procura, ligação, ligado e desligado disponíveis.
- Nenhum UUID, chave ou leitura médica Libre foi adicionada.

- Adicionados estados `A PROCURAR SENSOR` e `A AGUARDAR LEITURA`.
- Adicionadas capacidades declarativas da fonte de dados.
- Adicionado histórico circular limitado a 24 leituras fiáveis.
- Preparada gravação FIT opt-in; desativada até existir uma fonte BLE real.
- Build preparado para gerar `.prg` e `.iq` para `fenix6xpro`.

## 0.1.0 — 15/12/2026

- Criação do projeto independente de tipo Data Field para `fenix6xpro`.
- Implementação de modelo `GlucoseReading`, estados e fonte simulada.
- UI adaptável a campo pequeno ou completo.
- Identificação explícita de dados demo, antigos e ausentes.
- Configuração persistente entre mg/dL e mmol/L.
- Placeholder BLE sem UUIDs, bypass ou integração especulativa.
- Compilação verificada no Connect IQ SDK.

## Unreleased
- BLE test pipeline: own test GATT profile, CCCD notifications, packet parser (uint16 mg/dL, trend, age). Compiles; not validated on hardware.
- Standard Bluetooth CGM profile (0x181F/0x2AA7) with SFLOAT parser replaces custom test packet; docs/real-ble-test.md for nRF Connect tests.
- 0.3.0: shows activity elapsed time (@mm:ss) when each BLE reading was received; BLE source no longer labelled DEMO.
