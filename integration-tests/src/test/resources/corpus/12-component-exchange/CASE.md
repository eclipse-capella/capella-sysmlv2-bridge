# Case 12 — Component exchange, component port and exchange allocation

Mapping rows CP-01 to CP-06, CE-01 to CE-09 and EA-01 to EA-03. Dimensions taken from the Capella metamodel (`fa::ComponentPort`, `fa::ComponentExchange`, `oa::CommunicationMean`, `information::PortAllocation`, `fa::ComponentExchangeCategory`, `fa::ComponentExchangeRealization`). Exchange allocation is tested here because an allocation only exists with component exchanges.

This case is **degraded** (MIG-52). Its valid counterpart is `12-component-exchange-canonical`.

## Covered variants

| Variant | Rules | Perspective |
| --- | --- | --- |
| **V12.01** Ports of orientation IN, OUT, INOUT, unset (UNSET) | CP-01, CP-02 | LA |
| **V12.02** Port without exchange item (generic feature `in`/`out [0..*] : ExchangeItem`) | CP-02 | OA, SA, LA |
| **V12.03** Port with two exchange items | CP-03 | LA |
| **V12.04** INOUT port with the same exchange item both ways | CP-03, MIG-13 | LA |
| **V12.05** Port whose features only come from an allocated function port (no exchange) | CP-03, CP-04 | LA |
| **V12.06** Function port allocated to the port, input and output | CP-04 | LA |
| **V12.07** Kind FLOW of ports and exchanges (not translated) | CP-05, CE-06 | all |
| **V12.08** Exchange between two sibling components, with zero, one and two exchange items | CE-01 to CE-04 | LA |
| **V12.09** Mechanisms EVENT, FLOW, OPERATION; exchange item without mechanism | CE-09 | LA |
| **V12.10** Exchange between two sub-components, owned by their parent | CE-01 | LA |
| **V12.11** Exchange between an actor and the system, owned by the Structure package | CE-01 | SA, LA |
| **V12.12** Exchange to a port delegated down to a sub-sub-component (two chained delegations) | CE-08 | LA |
| **V12.13** Delegation with exchange items on both ports; delegation whose features come from the other port | CE-08 | LA |
| **V12.14** Delegation carrying its own exchange items (accepted by Capella) | CE-08, MIG-14 | LA |
| **V12.15** Two homonym exchanges in the same component | MIG-5 | LA |
| **V12.16** Category of three exchanges; exchange in two categories; category owned by a component (moved); empty category (not written) | CE-07, MIG-75 | LA |
| **V12.17** Component exchange realization created by the actor transition | REAL-01 | LA |
| **V12.18** Operational communication means, with and without exchange item (generated ports) | CE-01, CE-04, MIG-10 | OA |
| **V12.19** Exchange between two Behavior components in PA, mechanism SHARED_DATA | CE-01, CE-04, CE-09, NODE-02 | PA |
| **V12.20** Exchange without ports, kind ASSEMBLY (reusable components tool) | CE-06, MIG-15 | PA |
| **V12.21** Port of kind STANDARD, unset orientation | CP-05, CP-02 | PA |
| **V12.22** Port with the same name as a sub-component (renamed) | CP-01, MIG-9 | LA |
| **V12.23** Exchange items named like reserved words (`frame`, `snapshot`) | MIG-16 | LA, PA |
| **V12.24** Two functional exchanges allocated to the same component exchange | EA-01 to EA-03 | LA |
| **V12.25** Functional exchange allocated to an exchange owned by a sub-component, and to an exchange owned by the Structure package | EA-01 | LA |
| **V12.26** Functional exchange owned by a sub-function, allocated (feature chain from the root function) | EA-01 | LA |
| **V12.27** Functional exchange carrying an exchange item, allocated | EA-01, FE-02 | LA |
| **V12.28** Interaction allocated to a communication mean | EA-01 | OA |
| **V12.29** Allocation in the Physical Architecture | EA-01 | PA |
| **V12.30** Function port allocations created by Capella when an exchange is allocated, also on a delegated port | CP-04 | LA, PA |
| **V12.31** Exchange owned by a component that no longer contains one of its ends (component Monitor moved out of Controller) | CE-01, MIG-11 | LA |
| **V12.32** Delegation between two components that are no longer nested (same move): written in the common ancestor | CE-08, MIG-11 | LA |
| **V12.33** Delegation (D 7) between two ports without exchange item, created with the "Delegation" tool | CE-08 | LA |
| **V12.33** Exchange item with the same name as the component exchange that carries it ("Video") | CP-03, CE-04, MIG-12 | LA |
| **V12.34** Function port allocated to a port of the parent while the function is performed by a sub-component: outside the method, accepted by Capella, written through the sub-component and reported — degraded | CP-04, MIG-99 | LA |

## Not applicable

Inherited metamodel attributes (`ownedTraces`, `ownedProtocols`…): translated by a mapping row or not translated by decision; a residual value is reported (MIG-80).

## Missing variants

None.

## Covered by another case

| Variant | Rules | Case |
| --- | --- | --- |
| Provided and required interfaces of a port | CP-06 | 22-interface |
| Component exchange carried by a physical link | PHYS-04 | 23-physical |

## Not feasible

| Variant | Reason |
| --- | --- |
| Functional exchange allocated to two component exchanges | The "Allocated Functional Exchanges" dialog does not offer an exchange that is already allocated |
| Functional exchange allocated to a delegation | The same dialog offers no exchange for a delegation |

## Findings

- The tool "Component Exchange with Delegations" gives the typed name to the delegation and names the exchange "C 1"; corrected by hand in the model.
- Reference models: IFE has 47 MIG-5 renamings and Level Crossing 104, mostly homonym operational interactions.
- Allocating a functional exchange also creates, in Capella, the allocations of the function ports to the component ports (CP-04), even on a port that is then delegated.
- Moving Monitor out of Controller in the explorer moves the component and its part but leaves the exchange Status and the delegation D 2 in Controller (MIG-11).

## Validity in Capella (Validate Model)

Degraded on purpose: all errors in LA, all from intended variants (MIG-52).

| Capella error | Cause | Variant |
| --- | --- | --- |
| DWF_DC_09 / DWF_DC_15 "Core allocates the non leaf function Process" | Process (not a leaf) is allocated to Core, and its sub-function Record too | COMP-08: function and sub-function both allocated |
| "The target of Sample Flow / Frame Flow / Health Check, the source of Picture, is not delegated to a leaf function" | These exchanges have their ports on Process, which is not a leaf | V12.26, V12.27 |
| DWF_DC_28 "D 2 of kind Delegation is out of place and useless" | Monitor moved out of Controller | V12.31 |

See `capella-validation.json`.
