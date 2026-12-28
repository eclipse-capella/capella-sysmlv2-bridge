# Case 12 canonical — Component exchange (valid Capella model)

Canonical counterpart of `12-component-exchange`: a minimal model with no Validate Model error.

## Covered variants

| Variant | Rules | Perspective |
| --- | --- | --- |
| **V12C.01** Chain Capture → Process → Display through two functional exchanges (Sample, Result) | FE-01 | LA |
| **V12C.02** One component per function, component ports holding the allocated function ports | COMP-08, CP-01 | LA |
| **V12C.03** Two component exchanges (Sample Link, Result Link) between ports consistent with the functional exchanges | CE-01 | LA |
| **V12C.04** Each component exchange allocates its functional exchange | EA-01 | LA |
| **V12C.05** Second functional exchange between the same functions (Sample Status), function ports allocated to the same component ports | FE-01, CP-04 | LA |
| **V12C.06** Two functional exchanges allocated to the same component exchange | EA-01, EA-02, EA-03 | LA |
| **V12C.07** Functional exchange Feature owned by the sub-function Analyse, between two leaf functions allocated to two components, allocated to the component exchange Feature Link (canonical counterpart of V12.26) | FE-01, COMP-08, CP-04, CE-01, EA-01 | LA |
| **V12C.08** Exchange item Sample Data (FLOW) on the functional exchange, on its two function ports and on the component exchange (canonical counterpart of V12.27) | EI-01, FE-02, FE-07, FPORT, CP-03, CE-04, CE-09, EA-01 | LA |
| **V12C.09** Common attributes not translated on the function Display: summary, review, sid, `visibleInDoc = false`, `visibleInLM = false`; nothing written | ELEM-04, ELEM-05, ELEM-06, ELEM-08, ELEM-11 | LA |

## Missing variants

None. In `12-component-exchange`, the only Capella errors come from intended variants: non-leaf function allocated (COMP-08), allocated exchanges with a non-leaf end (V12.26, V12.27), moved component (V12.31, V12.32). The other variants of that case raise no error and are not repeated here. COMP-08 (function and sub-function allocated) and V12.31/V12.32 (MIG-11) only exist in degraded form.

## Validity in Capella (Validate Model)

No error; 30 transition warnings (TC_DF_10, TJ_PA_01, TJ_PA_04). See `capella-validation.json`.
