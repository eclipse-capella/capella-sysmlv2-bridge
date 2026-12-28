# Case 18 — Capability and mission

Mapping rows CAP-01 to CAP-11 and MIS-01 to MIS-04. Dimensions taken from the Capella metamodel (`interaction::AbstractCapability` and its subclasses `oa::OperationalCapability`, `ctx::Capability`, `la::CapabilityRealization`; `ctx::Mission`; involvements, inclusions, extensions, generalizations, exploitations and realizations).

## Covered variants

| Variant | Rules | Perspective |
| --- | --- | --- |
| **V18.01** Operational capability, capability, capability realization | CAP-01 | OA, SA, LA |
| **V18.02** Involved entities (operational entity and actor); involved system and actors; involved component in LA | CAP-04 | OA, SA, LA |
| **V18.03** Involvement of the system added by Capella when a capability is created in a diagram | CAP-04 | SA |
| **V18.04** Operational process and functional chain owned by the capability (implicit involvement, not written) | CAP-03 | OA, SA |
| **V18.05** Two chains on the same exchange, owned by two capabilities | CAP-03 | SA |
| **V18.06** One and two included capabilities; inclusion copied by the transitions | CAP-07 | OA, SA, LA |
| **V18.07** Pre- and postcondition (same constraint): not translated | CAP-06 | SA |
| **V18.08** Extension: not translated | CAP-10 | SA |
| **V18.09** Generalization: deferred | CAP-11 | SA |
| **V18.10** Capability available in one mode and in two modes | CAP-09, MS-14 | SA |
| **V18.11** Capability in a sub-package; empty mission sub-package | MIG-46 | SA |
| **V18.12** Capability realization (OA to SA, SA to LA) | REAL-01 | SA, LA |
| **V18.13** Mission exploiting two capabilities, and one | MIS-01, MIS-02 | SA |
| **V18.14** Mission with the system and two actors involved | MIS-03 | SA |
| **V18.15** Involved functions, also performed by the chain owned by the capability | CAP-02 | SA |
| **V18.16** Chains owned elsewhere (by a function, by another capability) and involved | CAP-03 | SA |
| **V18.17** Capability realization in PA, created by the LA to PA transition (with inclusions and involved system) | CAP-01, CAP-04, CAP-07, REAL-01 | PA |
| **V18.18** Property value on a capability | ELEM-09, PV-01 | SA |
| **V18.19** Diagrams of the model (OAIB, OCB, SDFB, MCB, CC, CM) read from the `.aird` | VIEW-01, VIEW-02, VIEW-05, VIEW-06 | OA, SA |
| **V18.20** Capability sub-package "Advanced" (LA) with two capability realizations (Scroll, Zoom) and a CRB attached to the sub-package | CAP-01, VIEW-05 | LA |

## Not applicable

| Variant | Reason |
| --- | --- |
| Sub-mission (MIS-04) | Not feasible in Capella (a mission does not contain a mission) |
| Missions exploiting the capability (CAP-05) | Derived, nothing to write |
| Inherited attributes of `AbstractCapability` and `Mission` | Translated by a mapping row or not translated by decision; a residual value is reported (MIG-80) |

## Missing variants

None.

## Covered by another case

| Variant | Rules | Case |
| --- | --- | --- |
| Scenario of a capability | CAP-08 | 26-scenario |

## Not feasible

| Variant | Reason |
| --- | --- |
| Extension point (`abstractCapabilityExtensionPoints`, CAP-10) | Neither the user interface nor the API creates it; not translated anyway |
| Capability realization in EPBS | No PA to EPBS capability transition |

## Findings

- Capella adds the involvement of the system to every capability and mission created in a contextual diagram: the system appears in almost every `involvedComponents`.
- A chain created with a capability as owner also gets an involvement (`FunctionalChainAbstractCapabilityInvolvement`) to that chain: not written ("Stored once").
- The OA to SA capability transition creates the included capability and the inclusion, not the operational process.

## Validity in Capella (Validate Model)

No error (warnings DCOV_xx, DWF_CA_07, DWF_UC_02: noise of a thin model). Canonical case. See `capella-validation.json`.
