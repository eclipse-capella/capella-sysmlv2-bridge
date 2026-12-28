# Case 22 canonical — Interface (valid Capella model)

Canonical counterpart of `22-interface`. Intended errors fixed in Capella: I_19 (the package `Diagnostics` renamed `Diagnostics Pkg`, the interface keeps its name) and DWF_I_21 twice (protocols of the exchange item allocation of `Raw X` set to UNSET, as its exchange item has no mechanism).

## Covered variants

All the variants of `22-interface`, except V22I.15 (interface and homonym sub-package: distinct names here), V22I.19 and V22I.20 (degraded only).

| Variant | Rules |
| --- | --- |
| **V22I.07** (canonical) Protocols set and consistent with the mechanism: Raw X in EVENT with send protocol BROADCAST, Raw Y in SHARED_DATA with receive protocol READ | IF-06 |
| **V22I.16** Mechanism of the items carried by the flows of the component exchange (`EventMechanism`, `SharedDataMechanism`) | CE-09, EI-02 |
| **V22I.18** INOUT port `Svc Out` with a single outgoing exchange item, exchange `Service Data` to the IN port `Svc In` | CP-02 |

## Missing variants

None.

## Not feasible (canonical)

| Variant | Reason |
| --- | --- |
| Interface and homonym sub-package (MIG-9, V22I.15) | A Capella I_19 error by nature; covered by `22-interface` |

## Validity in Capella (Validate Model)

No error; 30 warnings (DCOM_06/09, DCOV_01, DWF_I_13, TC_I_03, TJ_*). The input project only has the `.capella`. See `capella-validation.json` and `capella-validation-report.html`.
