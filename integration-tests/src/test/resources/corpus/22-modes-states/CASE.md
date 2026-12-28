# Case 22 — Modes and states

Mapping rows MS-01 to MS-22 and FC-10. Dimensions taken from the Capella metamodel (`capellacommon::StateMachine`, `Region`, `Mode`, `State`, `StateTransition`, pseudo-states, `ChangeEvent`, `TimeEvent`, `AbstractStateRealization`, `StateTransitionRealization`, `AbstractFunction.availableInStates`, `FunctionalChain.availableInStates`).

This case is **degraded** (MIG-52). Its valid counterpart is `22-modes-states-canonical`.

## Covered variants

| Variant | Rules | Perspective |
| --- | --- | --- |
| **V22M.01** Mode machine, state machine | MS-01, MS-02 | SA, LA |
| **V22M.02** State machine of an operational entity | MS-01 | OA |
| **V22M.03** Several machines on one component (three) | MS-01 | SA, LA |
| **V22M.04** Empty machine ("System State Machine" created by Capella, "User States"): not written | MIG-35 | SA, LA |
| **V22M.05** Machine owned by a class: not translated | MS-17 | SA, LA |
| **V22M.06** Composite mode with one region (and the empty region "region" that Capella adds) | MS-03, MIG-36 | SA, LA |
| **V22M.07** Concurrent regions in the machine and in a state (`parallel`) | MS-03 | SA, LA |
| **V22M.08** Initial states at each level; final state in a composite and in the machine | MS-04 | SA, LA |
| **V22M.09** Choice: guard, "otherwise" branch in description, incoming trigger (change event) | MS-05, MIG-37, MS-10, MS-13 | SA, LA |
| **V22M.10** Deep history (with a composite below) and shallow history without initial state | MS-06, MIG-38 | SA, LA |
| **V22M.11** Named, unnamed and self transitions | MS-07 | SA, LA |
| **V22M.12** Transition between two levels (sub-mode to a mode of the machine) | MIG-41 | SA, LA |
| **V22M.13** Trigger: functional exchange without item (item created), with one item, with two items | MS-08, MIG-39 | SA, LA |
| **V22M.14** Trigger: exchange item alone | MS-08 | SA, LA |
| **V22M.15** Trigger: exchange allocated to a component exchange (`via` the system port) and not allocated | MS-08 | SA |
| **V22M.16** Trigger: function (item created) | MS-20 | SA, LA |
| **V22M.17** Trigger: operation of a class (text in `doc`) | MS-21 | SA, LA |
| **V22M.18** Trigger: free-text change event (text in `doc`) | MS-13, MIG-40 | SA, LA |
| **V22M.19** Two triggers on a transition: one transition per trigger (`'emergency (2)'`) | MIG-39 | SA, LA |
| **V22M.20** Description of the trigger | MS-09 | SA, LA |
| **V22M.21** Guard (text in `doc`) | MS-10, MIG-82 | SA, LA |
| **V22M.22** Effect: function; effect: functional exchange with item | MS-11 | SA, LA |
| **V22M.23** `kind` internal (default), local, external: not translated | MS-19 | SA, LA |
| **V22M.24** Entry functions (two, in an `action`), do and exit functions | MS-12 | OA, SA, LA |
| **V22M.25** Function and functional chain available in a mode | MS-14, FC-10 | SA, LA |
| **V22M.26** Function available in a state that already launches it, or in a sub-state of a state that launches it | MIG-43 | OA, SA, LA |
| **V22M.27** Realization of modes, states and named transitions (created by the SA to LA transition) | MS-15 | LA |
| **V22M.28** Realization of an unnamed transition: the SA transition gets a generated name (`'entry to off'`) and the realization is written | MIG-42 | SA, LA |
| **V22M.29** Item created in SA, reused in LA by the exchange or function that realizes the SA one | MIG-45 | LA |
| **V22M.30** Fork (to the initial states of both regions), join (two sources, one per region), terminate, entry and exit points | MS-16, MIG-69 | SA, LA |
| **V22M.31** Derived references (`referencedStates`, `involvedStates`) | MS-18 | SA, LA |
| **V22M.32** Mode named with a reserved word (`'entry'`) | MIG-16 | SA, LA |
| **V22M.33** Time events AFTER and AT, as second trigger: text kept in `doc` | MS-13, MIG-40 | SA |
| **V22M.34** Functions allocated to the component, as in SA: the LA model is valid for Capella | COMP-08 | LA |
| **V22M.35** Leaf function not allocated (`Command Mouse` in LA): warning DWF_DC_14 kept; migrated without failure | MIG-52 | LA |
| **V22M.36** Initial state followed by a choice (`Start type`, two branches) in a composite mode: the choice becomes a state, each branch a transition | MS-04, MS-05, MIG-44 | SA |
| **V22M.37** General fork one target of which is not the initial state of its region: `dispatch` emulation; entry and exit points with transitions | MS-16, MIG-69 | SA |
| **V22M.38** Realized initial transition: `transition first start then` (MS-04); an SA initial transition realized by LA is named `'start to <target>'` (MIG-42), the LA one carries its `Realization` (MS-15), also to a `dispatch` state | MS-04, MS-15, MIG-42 | SA, LA |

## Not applicable

| Variant | Reason |
| --- | --- |
| Event realization (`StateEventRealization`, created by the transition) | Not covered by the mapping (MS-15 lists modes, states and transitions) |
| Inherited attributes of `StateMachine`, `State`, `StateTransition` | Translated by a mapping row or not translated by decision; a residual value is reported (MIG-80) |

## Missing variants

None.

## Covered by another case

| Variant | Rules | Case |
| --- | --- | --- |
| Capability available in a mode or state (`allocate <capability> to <state>`) | MS-14 | 18-capability-mission |

## Not feasible

| Variant | Reason |
| --- | --- |
| Triggers of MS-22 (function port, component exchange, scenario event) | Capella does not offer them and its validation reports them (MDCHK_StateTransition_Trigger); MS-22 is "Not translated – rarely used" |
| Machine mixing modes and states | Refused by Capella (DWF_SM_06) |
| State invariant (`State.stateInvariant`) | No field in the user interface nor in the API |
| Change event with a valid SysML v2 expression (`accept when`) | Capella only stores free text: kept in `doc` (MIG-40) |

## Findings

- Capella creates an empty region "region" in every mode or state, and an empty "System State Machine" on every system (MIG-36, MIG-35).
- A `perform` without name takes the name of the function: a created item with the name of a performed function ("Run Self Test") is not found by a simple name; it is designated `Data::'…'` (textual).
- The incoming transition of a choice ("check") has a realization in LA; it disappears when the choice is split (MIG-37).
- The "Time Event" button of the triggers creates the event in the Data package of the perspective, of kind AT by default; the expression is free text ("5 [s]", "2030-01-01").
- Machines are written with `[1]` (`#modes exhibit state <name> [1]`); several machines on one component cover concurrent machines.

## Validity in Capella (Validate Model)

Degraded on purpose: 2 intended errors, DWF_SM_01 (two initial states in the concurrent regions, V22M.07). Entry and exit points have transitions and are valid. See `capella-validation.json`.
