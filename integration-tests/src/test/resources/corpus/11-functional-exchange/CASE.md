# Case 11 — Functional exchange

Mapping rows FE-01 to FE-07. Dimensions taken from the Capella metamodel (`fa::FunctionalExchange`, `fa::ExchangeCategory`, `fa::FunctionalExchangeRealization`, `information::ExchangeItem.exchangeMechanism`).

## Covered variants

| Variant | Rules | Perspective |
| --- | --- | --- |
| **V11.01** Exchange between two sibling functions, without exchange item | FE-01, FE-03, FE-04 | SA, LA |
| **V11.02** Operational interaction (no ports in Capella) | FE-01, MIG-10 | OA |
| **V11.03** Exchange carrying one exchange item | FE-02 | LA |
| **V11.04** Exchange carrying two exchange items | FE-06 | LA |
| **V11.05** Mechanisms EVENT, OPERATION, FLOW; exchange item without mechanism (UNSET) | FE-07 | LA |
| **V11.06** Exchange with two exchange items, only one of which has a mechanism | FE-07, EI (Decisions) | LA |
| **V11.07** Output port used by two exchanges, each with its exchange item | FE-02, FPORT-04 | LA |
| **V11.08** Exchange between two sub-functions (owned by their common parent) | FE-01 | LA |
| **V11.09** Exchange whose source or target is a sub-function (feature chain) | FE-03, FE-04 | LA |
| **V11.10** Two homonym exchanges between the same functions (accepted by Capella) | MIG-5 | LA |
| **V11.11** Default Capella exchange name ("FunctionalExchange 4") | ELEM-02 | LA |
| **V11.12** Exchange realization created by the SA to LA transition | REAL-01 | LA |
| **V11.13** Category of three exchanges; exchange in two categories; category listing an exchange of a sub-function | FE-05 | LA |
| **V11.14** Category without exchange (not written) | FE-05, MIG-75 | LA |
| **V11.15** Mechanism SHARED_DATA | FE-07 | LA |
| **V11.16** Exchange with two exchange items of different mechanisms: no mechanism written, reported | FE-06, FE-07, MIG-78 | LA |
| **V11.17** Operational interaction carrying an exchange item (generated parameters typed by it) | FE-02, MIG-10 | OA |
| **V11.18** Port and exchange in LA typed by an exchange item of the System Analysis (`SA::Interfaces::…`) | FPORT-03, FE-02, EI-01 | LA |
| **V11.19** Exchange created in PA by the LA to PA transition: realization chain SA, LA, PA | FE-01, REAL-01 | PA |
| **V11.20** Exchange realizing two exchanges | REAL-01 | PA |
| **V11.21** Exchange item with the same name as the exchange that carries it ("To Filter") | FE-02, MIG-12 | LA |
| **V11.22** Exchange item with the same name as the target function of the exchange ("Smooth") | FE-02, MIG-12 | LA |
| **V11.23** Exchange item with the same name as the output port it types ("FOP 2"); input port of the other function typed by the same item; exchange carrying it | FPORT-03, FE-02, MIG-12 | LA |

## Not applicable

Inherited metamodel attributes (`ownedTraces`, `sourceFunctionOutputPort`…): translated by a mapping row or not translated by decision; a residual value is reported (MIG-80).

## Missing variants

None.

## Covered by another case

| Variant | Rules | Case |
| --- | --- | --- |
| Exchange involved in a functional chain | FC-03 | 10-functional-chain |
| Exchange allocated to a component exchange | EA-01 | 12-component-exchange |

## Not feasible with the Capella tools

- Functional exchange category owned by a component: a component only offers component exchange categories.
- Routing function in the Operational Analysis: not offered.
- Exchange from a function to itself, or between a function and its own sub-function: refused by the user interface (consistent with Arcadia: exchanges join leaf functions).

## Findings

- An operational interaction joins two activities without ports; a flow between the two actions themselves is refused by the SysML v2 pilot implementation. The expected model has generated ports `out 'FOP n'` / `in 'FIP n'`, as Capella names ports (MIG-10).
- The "Realized Exchanges" field proposes every exchange of the previous perspective: an exchange can realize two.

## Validity in Capella (Validate Model)

No error (warnings only). Canonical case. See `capella-validation.json`.
