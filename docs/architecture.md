# Arquitetura

O projeto separa UI, modelo e fontes de dados.

- `CgmDataField`: ciclo de vida do Data Field e desenho adaptável.
- `GlucoseReading`: valor em mg/dL canónico, tendência, timestamps e validade.
- `GlucoseState`: estados visíveis do protótipo.
- `MockGlucoseSource`: dados fictícios determinísticos.
- `BleGlucoseSource`: reserva futura; não contém protocolo, UUID ou segredo.
- `CgmSettings`: unidade persistida em storage local.

O fluxo atual é:

```text
MockGlucoseSource -> GlucoseReading -> CgmDataField -> Graphics.Dc
```

O fluxo real autorizado deverá ser:

```text
CGM autorizado -> BleDelegate -> BleManager -> GlucoseReading -> CgmDataField
```

Nenhum callback de desenho ou `compute()` deverá bloquear à espera de BLE.
