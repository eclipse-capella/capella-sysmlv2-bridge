# Case 26 — Scenario

Mapping rows SC-01 to SC-37. Dimensions taken from the Capella metamodel (`interaction::Scenario`, `InstanceRole`, `SequenceMessage`, `MessageEnd`, `StateFragment`, `CombinedFragment`, `InteractionOperand`, `InteractionUse`, `Execution`, `ConstraintDuration`, `ScenarioRealization`, `ArmTimerEvent`, `CancelTimerEvent`, `Gate`).

The time order of a scenario is taken from the order of its fragments in the `.capella` file; it was checked against the displayed diagrams (MIG-64). Combined fragments, references and durations were drawn in the Capella user interface.

## Covered variants

| Variant | Rules | Perspective |
| --- | --- | --- |
| **V26.01** Empty scenario, owned by a capability | SC-01, CAP-08 | OA, SA, LA, PA |
| **V26.02** Scenario with the same name as a scenario of another capability; with the same name as its capability; reserved name `first`; two scenarios with the same name in the same capability; names `done` and `start` | SC-01, MIG-16, MIG-55, MIG-66 | LA |
| **V26.03** ES: lifelines of a component, an actor, a sub-component; component without message | SC-02, MIG-60 | SA, LA, PA |
| **V26.04** Role lifeline in an OES (`Role 1`): not written. No message on it (the editor needs two activities to create an interaction) | SC-30 | OA |
| **V26.05** FS, OAS: lifelines of a function, of an activity; same function on two lifelines | SC-03 | OA, SA, LA |
| **V26.06** Functional exchange message between two components; to a function of a sub-component; same exchange twice; two exchanges between the same ports | SC-05 | SA, LA |
| **V26.07** Functional exchange message between two function lifelines; interaction between activities (OAS, OES) | SC-05 | OA, SA |
| **V26.08** Message from a component to itself | SC-05 | LA |
| **V26.09** Exchange with one declared item (operation mechanism); exchange with two items of different mechanisms; message carrying only one of the two items; return of a synchronous call carrying the item of the call | FE-02, FE-06, FE-07, SC-08, SC-20 | LA |
| **V26.10** Function on a component lifeline; the same twice; long function (covering messages); function of a sub-component | SC-04, SC-09, MIG-58 | LA |
| **V26.11** Interface message: item in an interface (`ExchangeItemAllocation`); item alone; same item both ways; same item in two interfaces | SC-06, SC-35, MIG-101 | LA |
| **V26.12** Message carrying a component exchange (without stated exchange item); two exchanges between the same ports; communication mean (OES) | SC-07 | OA, LA |
| **V26.13** Call with return branch (IS, FS, OES, OAS); synchronous call without return | SC-08, SC-22, MIG-56, MIG-62 | OA, LA |
| **V26.14** Order: messages without common lifeline; function between two messages; state between two messages | SC-09, MIG-64 | LA |
| **V26.15** ALT with 2 and 3 operands; OPT; guard as expression, as free text, "else", no guard | SC-10, SC-12, MIG-61, MIG-82 | LA |
| **V26.16** PAR with 2 operands; LOOP; ALT in LOOP; empty fragment; fragment covering a lifeline without message | SC-11, SC-36 | LA |
| **V26.17** Operators SEQ, STRICT, CRITICAL, ASSERT, IGNORE, CONSIDER, UNSET (content flattened); NEG (content dropped) | SC-13, MIG-57 | LA |
| **V26.18** Reference to a scenario of the same capability, of another capability; the same twice | SC-14 | LA |
| **V26.19** Mode and state on a component lifeline; the same twice; sub-state; mode of a parent component. The mode or state is not in the chain of successions: the element that follows it (a function of a sub-component, a LOOP fragment) specializes its `timeEnclosedOccurrences`; a mode that is the last element of the time axis has no position in time and is reported | SC-15, SC-16, MIG-63 | LA |
| **V26.20** Mode on a function lifeline (FS) | SC-16 | SA |
| **V26.21** Realization to the previous perspective (same kind, other kind); two realized scenarios; realization in the same perspective (not written) | SC-17, SC-18 | SA, LA |
| **V26.22** Exchange context as expression, as free text | SC-19, MIG-82 | LA |
| **V26.23** Diagram of each kind (ES, FS, IS, OES, OAS); scenario without diagram | SC-21, SC-32, MIG-60 | OA, SA, LA |
| **V26.24** Creation, destruction; armed and cancelled timer; found and lost messages | SC-23, SC-24, SC-25, MIG-59 | OA, LA |
| **V26.25** Duration; pre- and postcondition | SC-26, SC-27, MIG-59 | LA |
| **V26.26** "Shared Data / Event" lifeline (IS): the item is written, the lifeline is not | SC-29, MIG-59 | LA |
| **V26.28** `merged = true` (empty scenario) | SC-01, SC-33 | LA |
| **V26.29** Lifelines of sub-entities on two levels in an OES; the lifeline designates the component through its parents | SC-02, COMP-09 | OA |
| **V26.30** Message in the PA ES carrying a component exchange (ports without exchange item) | SC-07, CE-01 to CE-03, CP-02 | PA |
| **V26.31** Precondition "Sensor powered" and postcondition "Movement stored": not translated, reported | SC-27, MIG-59 | LA |
| **V26.32** Function port of `Capture Movement` (performed by the sub-component Optics) allocated to the port CP 2 of Sensor Unit: outside the method, accepted by Capella; written `Optics.'Capture Movement'.'FOP 1'` and reported — degraded | CP-04, MIG-99 | LA |
| **V26.33** Message that carries a component exchange and states an exchange item (`exchangedItems`): the messages `Cable` and `Debug Cable` of [ES] Check sensor state `Sensor Status`, conveyed by both exchanges. The message owns a flow named as the feature of the port; the order is written on this flow (flow then flow, flow then interface usage without item) | SC-07, SC-09, SC-20, CE-04 | LA |

## Missing variants

None.

## Covered by another case

| Variant | Rules | Case |
| --- | --- | --- |
| IS in EPBS with configuration item lifelines | SC-31 | 28-epbs, V28.13 |

## Not feasible

| Variant | Reason |
| --- | --- |
| `Gate` (SC-34) | Tried in the Capella 7.1 user interface: a message to a reference (`InteractionUse`) is refused, and no tool creates a `Gate` |
| Activity fragment of an OES on an activity of another entity | The Activity tool only offers the activities allocated to the entity of the lifeline |

## Findings

- New scenarios have the kind UNSET by default in Capella; Validate Model reports DWF_DS_10 for them. The scenarios of this case have the kind DATA_FLOW.
- The two homonym scenarios `Twin scenario` raise no name-conflict diagnostic in Capella (MIG-66).
- A function placed on a component lifeline while allocated to a sub-component is accepted by Capella (MIG-58).
- Deleting through EMF an element that others reference leaves dangling involvements (EMF.1 errors): delete in the user interface.

## Validity in Capella (Validate Model)

Degraded: 1 error, DWF_DS_14 (Cancel Timer outside the execution of its arming message), kept although the Cancel Timer was recreated with the palette tool inside the execution of the arming message; the criterion of the rule is not identified. 87 warnings (design and transition, including TC_DS_03 "scenario not realized"). See `capella-validation.json`.

State of 2026-12-17 (after V26.33): 1 error (DWF_DS_14, unchanged) and 89 warnings: 2 more DCOM_24, intended (the two `Cable` messages without item, compared with the exchange `Cable` that now conveys `Sensor Status`). Report: `capella-validation-report.html`.
