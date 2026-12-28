# Case 08 — Function and function port

Mapping sections: FUNC, FPORT, PKG-01, EI-01. Dimensions taken from the Capella metamodel (`fa::AbstractFunction`, `fa::FunctionInputPort`, `fa::FunctionOutputPort`).

This case is **degraded** (MIG-52). Its valid counterpart is `08-function-canonical`.

## Covered variants

| Variant | Rules | Perspective |
| --- | --- | --- |
| **V08.01** Function in each perspective (operational activity, system, logical, physical function) | FUNC-01 | OA, SA, LA, PA |
| **V08.02** Sub-functions on two levels | FUNC-02 | OA, LA |
| **V08.03** Function package in a function, package in a package | PKG-01 | LA |
| **V08.04** The five routing functions (Duplicate, Split, Route, Gather, Select) | FUNC-03 | LA |
| **V08.05** Condition of a Route and of a Select function (nothing written) | FUNC-04 (Deferred) | LA |
| **V08.06** Input port, output port | FPORT-01, FPORT-02 | LA, PA |
| **V08.07** Port with an exchange item; port without exchange item | FPORT-03 | LA, PA |
| **V08.08** Port with two exchange items | FPORT-04 | LA |
| **V08.09** Ports of a routing function | FPORT-01 to 03, FUNC-03 | LA |
| **V08.10** Two homonym output ports (error I_19), the second one renamed | MIG-4 | LA |
| **V08.11** Default Capella port names, with a space ("FOP 1") | ELEM-02 | LA, PA |
| **V08.12** Function realization created by the SA to LA transition | REAL-01 | LA |
| **V08.13** Exchange items in the Interfaces package | EI-01 | LA |
| **V08.14** Exchange item in the Data package and in a sub-package of Interfaces | EI-01 | LA |
| **V08.15** Port with three exchange items | FPORT-04 | LA |
| **V08.16** Routing function in SA, realized in LA by the transition (the Route kind is kept) | FUNC-03, REAL-01 | SA, LA |
| **V08.17** Routing function in PA (Duplicate) | FUNC-03 | PA |
| **V08.18** Port realizations created by the transition (3 `PortRealization`): nothing written, reported | REAL-07, MIG-54 | LA |
| **V08.19** Port and sub-function with the same name: no Capella error, SysML v2 conflict, port renamed | MIG-9 | LA |
| **V08.20** Function without name (rule I_10): `action 'Function 1' : Function;` | MIG-8 | LA |
| **V08.21** Function realizing two functions; function realized by two functions | REAL-01 | SA, LA |

## Not applicable

Inherited or secondary metamodel attributes that the mapping does not list: translated by a mapping row or not translated by decision; a residual value is reported (MIG-80).

## Missing variants

None.

## Covered by another case

| Variant | Rules | Case |
| --- | --- | --- |
| Function available in a mode or state | FUNC-05 | 22-modes-states |
| Port typed by an exchange item of another perspective | FPORT-03 | 11-functional-exchange |

## Not feasible in Capella

- `inout` port: Capella only has input and output ports.
- Routing function in OA: Capella does not offer it.

## Findings

- Level Crossing has 11 homonym ports of the same kind in a single function (I_19 errors): MIG-4 also applies to ports.
- The port `Alarm` and the sub-function `Alarm` of `Supervise` do not bother Capella but conflict in SysML v2 (same namespace): the port is renamed `'Alarm (2)'` (MIG-9).

## Validity in Capella (Validate Model)

Degraded on purpose: 3 errors, all from intended variants (MIG-52).

| Capella error | Cause | Variant |
| --- | --- | --- |
| DWF_DF_02 (twice) "Dispatch (ROUTE) must have only one outgoing port" | Route functions with two output ports | V08.09, V08.16 |
| I_19 "Emit contains 2 elements with conflicting names: Out" | Two homonym output ports | V08.10 |

The other messages (leaf functions not allocated, unused ports, functions not realized) are method warnings: the case tests functions alone. See `capella-validation.json`.
