# Case 22 — Interface

Mapping rows IF-01 to IF-07 and CP-06. Dimensions taken from the Capella metamodel (`cs::Interface`, `cs::ExchangeItemAllocation`, `cs::InterfacePkg`, `cs::ComponentPort.providedInterfaces / requiredInterfaces`, `la::ContextInterfaceRealization`).

This case is **degraded** (MIG-52). Its valid counterpart is `22-interface-canonical`.

## Covered variants

| Variant | Rules | Perspective |
| --- | --- | --- |
| **V22I.01** Interface without exchange item | IF-01 | OA, LA, PA |
| **V22I.02** Interface with one and two exchange items | IF-01, IF-02 | LA |
| **V22I.03** Interface carrying an exchange item of another perspective (SA) | IF-02 | LA |
| **V22I.04** Interface in a sub-package of Interfaces, with its exchange item | IF-01, IF-02 | LA |
| **V22I.05** Interface nested in an interface | MIG-18 | LA |
| **V22I.06** Interface with the same name as an exchange item of the same package (renamed "Command (2)") | MIG-9 | LA |
| **V22I.07** Send and receive protocols on the exchange item allocation (BROADCAST, ASYNCHRONOUS): not translated | IF-06 | LA |
| **V22I.08** Mechanism and `structural` of the interface: not translated | IF-07 | LA |
| **V22I.09** Interface realization created by the SA to LA transition | IF-04, REAL-01 | LA |
| **V22I.10** Port providing an interface and requiring another; the same interfaces with inverse roles on the other side | CP-06, IF-03 | LA |
| **V22I.11** Port providing three interfaces, one nested; INOUT port | CP-06, MIG-18 | LA |
| **V22I.12** Port without orientation requiring two interfaces, one in a sub-package and one renamed | CP-06, MIG-9 | LA |
| **V22I.13** Port with interfaces, without exchange nor allocated function port: no feature taken from the interfaces | MIG-19 | LA |
| **V22I.14** Component implementing an interface, component using it, without port: not translated | IF-05 | LA |
| **V22I.15** Interface with the same name as a sub-package of Interfaces ("Diagnostics"): the interface is renamed, the package keeps its name | MIG-9 | LA |
| **V22I.17** Diagrams of the model: LAB, IDB "IDB LA" and IDB "[IDB] Logical System" | VIEW-01, VIEW-02, VIEW-05 | LA |
| **V22I.18** INOUT port `Svc Out` whose only exchange item (`Status`, exchange `Service Data` to the IN port `Svc In`) goes out: the generic feature `in [0..*] : ExchangeItem;` is kept | CP-02, CP-03, CE-01, CE-04 | LA |
| **V22I.19** IN port `Wrong Way` source of the exchange `Degraded Data` (`Command`): `out item` read on the item, generic `in` feature kept for the declared direction, reported — degraded | CP-02, MIG-102 | LA |
| **V22I.20** UNSET port `Unset Port` target of `Degraded Data`: direction read on the item, original orientation lost and reported — degraded | CP-02, MIG-102 | LA |

## Not applicable

Inherited attributes of `cs::Interface` (visibility, abstract, final…): translated by a mapping row or not translated by decision; a residual value is reported (MIG-80).

## Missing variants

None.

## Covered by another case

- Exchange item realization (EI-05): `22-data-model`, V22D.23c.

## Findings

- Capella accepts an interface with the same name as an exchange item of the same package (different metaclasses); SysML v2 refuses both names in one package (MIG-9).
- Capella allows nested interfaces; the mapping says nothing about them (MIG-18).
- Level Crossing: 10 ports with interfaces but without exchange or allocation (MIG-19).

## Validity in Capella (Validate Model)

Degraded on purpose: 3 intended errors and 34 warnings.

| Capella error | Variant |
| --- | --- |
| I_19 interface and sub-package with the same name | V22I.15 |
| DWF_I_21 (twice) protocols set on an exchange item without mechanism | V22I.07 |

New warning I_20 "Orientation of source component port "Wrong Way" cannot be "IN"" (intended, V22I.19). The UNSET port target of an exchange (V22I.20) raises no diagnostic. See `capella-validation.json` and `capella-validation-report.html`.
