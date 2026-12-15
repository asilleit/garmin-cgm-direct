# Real BLE test with a phone as a simulated CGM

The watch talks directly over BLE to a peripheral that exposes the standard Bluetooth SIG
Continuous Glucose Monitoring Service. No real CGM sensor and no Abbott protocol are involved.

## Watch side
- Service `0x181F`, characteristic CGM Measurement `0x2AA7` (notify, CCCD enabled by the watch).
- Scan filter: advertised device name starting with `CGMTEST`.
- In the activity data-field menu, enable "BLE teste".

## Phone side (nRF Connect, free)
1. Advertiser tab: new advertising set, name `CGMTEST1`, connectable, add the service `0x181F`.
2. Configure GATT server: add service `0x181F` with characteristic `0x2AA7`, property Notify.
3. Connect from the watch (it pairs automatically), then send notifications with these values:

| Hex value | Meaning |
|---|---|
| `06 00 78 00 01 00` | 120 mg/dL, no trend, offset 1 min |
| `08 01 78 00 02 00 01 00` | 120 mg/dL, trend +1.0 mg/dL/min (rising) |
| `08 01 64 00 03 00 FE 0F` | 100 mg/dL, trend -2.0 mg/dL/min (falling fast) |
| `06 00 F4 01 04 00` | 500 mg/dL, accepted upper limit |
| `06 00 0A 00 05 00` | 10 mg/dL, rejected (below 40) |
| `06 00 FF 07 06 00` | SFLOAT NaN, rejected |

SFLOAT: 12-bit signed mantissa plus 4-bit exponent. A repeated time offset is treated as the same
reading and does not refresh the measurement time. The measurement time is the receive time because
the session start time is not used (no RACP history).

## Expected results
- Searching: state `A PROCURAR`, then `A LIGAR`, then `A AGUARDAR LEITURA`.
- After the first valid packet: value, trend and `LIGADO`.
- No packet for more than 900 s: `DADOS ANTIGOS` with `--`.
- Turn off the phone Bluetooth: `DESLIGADO`, automatic retry with backoff.
- Invalid or out-of-range packets never produce a number (never 0).

Record each result in `tests/test-cases.md`. Never use real patient data in logs or screenshots.
