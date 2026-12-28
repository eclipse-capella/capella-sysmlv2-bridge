# Capella to SysML v2 migration rules

## 1. Introduction

### 1.1 Purpose

This document lists the rules that a migration from a Capella model to a SysML v2 model built on the Arcadia SysML v2 library must follow, beyond the mapping of the library.

- The **mapping** (`doc/ArcadiaLibraryMapping.md` and `doc/mapping/` in eclipse-capella/arcadia-sysmlv2-lib) says what a SysML v2 model contains, whether it is written from scratch or migrated. It is the reference for the target model.
- These **migration rules** cover what only a migration needs: Capella models that the mapping does not foresee (invalid but saved models, legacy settings, free text where SysML v2 expects an expression), names that SysML v2 does not accept as Capella gives them, choices left open by the mapping, and what the migration report must say.

The test that decides where a rule goes: *is it useful when a model is built from scratch?* If yes, it belongs to the mapping. If it only concerns models migrated from Capella, it is a migration rule.

The rules were found by migrating a corpus of Capella test models (one case per mapping section, each with all the variants of the concept) and six reference models (In-Flight Entertainment System, Level Crossing, ARCADIA-JLV, AIDA control desk, Hubble, coffee machine) with a local prototype, and checking each output against expected SysML v2 files written by hand from the mapping. The corpus (`integration-tests/src/test/resources/corpus`, see its `README.md`) and the reference models (`integration-tests/src/test/resources/models`) are provided with these rules; the prototype is not.

### 1.2 Identifiers and status

- Each rule keeps its identifier `MIG-<n>`; identifiers are never reused (MIG-86 is reserved and unused). Rules are grouped by mapping section; the number gives no order.
- **Decided** gives the date of the decision. A rule marked *provisional* applies until the open point it cites is closed.
- **Mapping** lists the mapping lines the rule completes.
- **Corpus** lists the corpus variants that exercise the rule, when there are some (`V<case>.<n>`, see the `CAS.md` file of each case).

### 1.3 Categories

Each rule has a category:

| Category | Meaning | Who applies it |
|---|---|---|
| **M** (model) | What to create in the SysML v2 model, where, with which values, and what to report. | Every migration. |
| **N** (names) | Renamings imposed by SysML v2 name rules: two members of a namespace must have different names. Capella accepts such homonyms. | Every migration in its default mode. The migration has two modes (MIG-53): *rename* (default, the model stays valid) and *keep Capella names* (the name conflicts remain, as warnings). The N rules apply in the first mode only. |
| **T** (text) | Rules that exist only because the prototype writes the textual notation: references resolved by name, qualified paths, quoting, names given only so that the text can designate an element. | A tool that builds the model through services, where references are object links, does not need them; the textual export of the model must handle them. They are grouped in Annex A. |
| **O** (option) | Settings of the migration tool. | The migration tool. |

The mark **R** means that the rule requires an entry in the migration report (section 15).

Some rules mix a model part and a textual part; both parts are given, and the textual part is listed again in Annex A.

### 1.4 General policy

**MIG-52 — Invalid but saved Capella models** (M, R). Capella saves models that its own validation reports as invalid (empty chain, sequence link with no exchange nor involvement link, lone ITERATE node, fork with no input…). Such models are real models to migrate. The migration does not stop and does not skip them: it writes what the mapping allows and reports each deviation as a warning, not as a failure. *Decided 2026-12-08. Mapping: FC-01, FC-05, FC-12. Corpus: the "degraded" variants of each case.*

**MIG-80 — Residual attributes of the Capella metamodel** (M, R). Attributes that the Capella user interface neither shows nor creates are not translated: `ownedMigratedElements`, `realizedFlow`, `namingRules`, `isMulticast`, `isMultireceive`, `kindOfRate`, `rate`, `probability`, `weight`, `interrupts`, `exchangeSpecifications` (functional exchange), exchange item instances, `ownedProtocols` and `isAbstract` (component port). A value that differs from the default is reported with its element. *Decided 2026-12-13. Corpus: V10.22 (degraded). None of the six reference models has one.*

**MIG-3 — Model name and short name** (O, M; T for the quoting). The migrated model takes the name of the Capella project. No short name is written (Capella has none); the migration tool may offer to give one (optional argument). No `doc Version` is written. *Decided 2026-12-11.*

**MIG-53 — Two naming modes** (O). The renamings of category N (MIG-4, MIG-5, MIG-9, MIG-66, MIG-79, MIG-93, MIG-94) change the names seen by customers who generate code, documents or checks from their models. The migration therefore has two modes, chosen by a flag: *rename* (default) applies the N rules, so that the model stays valid; *keep Capella names* writes the names as they are and accepts the SysML v2 name conflicts (warnings; references by name to homonyms become ambiguous in the textual notation). In both cases the report lists the elements concerned, and the user documentation highlights the default behaviour and the renamings. *Decided 2026-12-15 as a requirement for the bridge. Not implemented in the prototype; the corpus checks the default behaviour.*

## 2. Names

These rules rename elements that SysML v2 does not accept with their Capella names. The suffix is always ` (2)`, ` (3)`… in model order; the first element keeps its name. Each renaming is reported (R) with the old and the new name. They apply in the default *rename* mode; in the *keep Capella names* mode (MIG-53) no renaming is done and each conflict is reported instead.

**MIG-4 — Sibling functions, components or function ports with the same name** (N, R). Capella reports them as error I_19 "Name conflict" (active by default, severity ERROR) but saves them. The second one is renamed; the report lists each renaming as an I_19 error of the source model. *Decided 2026-12-05. Mapping: ELEM-02.*

**MIG-5 — Exchanges with the same name** (N, R). Functional exchanges, component exchanges and physical links with the same name in the same container. Capella exempts them from I_19, so they are legitimate Capella models (Level Crossing: 156 functional exchanges out of 323, 24 component exchanges out of 89, 40 physical links out of 91 have a homonym sibling). In SysML v2 two members with the same name (or the same short name) conflict, and an exchange without name cannot be referenced. *Decided 2026-12-08. Mapping: FE, CE, PHYS.*

**MIG-9 — Port with the same name as a sub-function, a sub-component or an opposite port** (N, R). No Capella error, but a name conflict in the SysML v2 namespace. The port is renamed. *Decided 2026-12-08. Mapping: ELEM-02, FPORT-01.*

**MIG-66 — Two scenarios with the same name in the same capability** (N, R). Capella accepts it and its validation reports nothing. The second one is renamed. *Decided 2026-12-10. Mapping: SC-01. Corpus: case 26.*

**MIG-79 — Non-navigable association role named like a property** (N, R). In `end <role> [m] item <end> : <class>`, the role becomes a feature of the class, which can conflict with a property of that class (typical case: reflexive association with Capella default names). The role is renamed. Only the properties owned by the class are examined, not the inherited ones. *Decided 2026-12-12; extended by MIG-93. Mapping: DATA-06. Corpus: V22D.32.*

**MIG-93 — Two properties of a class, or two elements of an exchange item, with the same name** (N, R). Capella reports I_19 but saves them. The second one is renamed. A non-navigable role with the name of a property of either class, or of the navigable property, is renamed too. *Decided 2026-12-15. Mapping: ELEM-02, DATA-06. ARCADIA-JLV: 15 cases.*

**MIG-94 — Two functions with the same name allocated to the same component** (N, R). A `perform` without name takes the name of the function it references, so two of them conflict. The second one is written `perform action '<name> (2)' references <function>;`. *Decided 2026-12-15. Mapping: COMP-08. ARCADIA-JLV: 5 cases.*

## 3. Model structure, packages and common elements

**MIG-1 — Root component name** (M). The root component keeps the name it has in the migrated model ("Logical System", "Control system"…), not the default-structure name `system`. *Decided 2026-12-11 (reverses the decision of 2026-12-05). Mapping: STRUCT-12, ELEM-02.*

**MIG-2 — Root function name** (M). The root function keeps its name in the migrated model ("Root Logical Function"…), not `'Root Function'`. *Decided 2026-12-11. Mapping: STRUCT-11, ELEM-02.*

**MIG-28 — Standard libraries** (T, see Annex A). The migrated model, which is not built on the default-structure file, imports at its top the same libraries as the default structure (`Arcadia`, `ModelingMetadata`, `ScalarValues`, `ISQ`, `SI`, `MeasurementReferences`, `Quantities`), whether used or not. A standard unit exposed by a view is not written. *Decided 2026-12-11. Mapping: STRUCT-01, STRUCT-07, DATA-13, DATA-27.*

**MIG-71 — Interface, data and capability packages owned by a component** (M, R). Not translated as such (PKG-12): their content moves to the `Interfaces`, `Data` or `Capabilities` package of the perspective. The visibility restricted to the component is lost and reported. *Decided 2026-12-12. Mapping: PKG-12.*

**MIG-70 — Project-specific progress statuses** (M, O, R). `StatusKind` is a library enumeration and cannot be redefined. The migration takes a correspondence table from Capella statuses to `StatusKind` values (setting; default: "TODO" gives `tbd`). A status without an entry in the table is not written and is reported. *Decided 2026-12-12. Mapping: ELEM-07. Corpus: V20.20.*

**MIG-81 — Constraint attached to an element** (M, R). A Capella constraint is always free text (`capella:linkedText`). It is written `comment <name> about <constrained elements> /* text */`. The links of the text (`hlink://`) are replaced by the name of the element. A constraint without name gives a comment without name. Without constrained element there is no `about` (the comment is in the element). A constraint without text is written as an empty comment and reported. *Decided 2026-12-13. Mapping: ELEM-12. Corpus: V20.14 to V20.16.*

**MIG-98 — Traces drawn by the modeler** (M; T for the qualification). A `GenericTrace` or `JustificationLink` is written `dependency from <source> to <target>;`, the source being named (never `self`, which designates the `self` feature of the standard library). *Decided 2026-12-15. Mapping: ELEM-17. Corpus: case 20; ARCADIA-JLV 52 traces, AIDA 43.*

**MIG-73 — Transition traces** (M, R). `TransfoLink` traces are not translated (REAL-05). The migration reports them as out of scope, with the key values they carry. They remain retrievable through the identifiers kept in `aliasIds` (ELEM-10: set by the migration on each element; two values for a component and its part). *Decided 2026-12-12. Mapping: REAL-05, ELEM-10.*

**MIG-96 — Requirements add-on** (M, R). Elements of the Capella Requirements add-on (`Requirements:*`, `CapellaRequirements:*`) are not translated and are reported (information). *Decided 2026-12-15. Mapping: REQ (Decisions).*

## 4. Components and EPBS

**MIG-6 — Component typed by several parts (multipart mode)** (M, R). The multipart mode (not the default, not recommended) is not translated: only the part owned by the container of the component is written; physical link ends and component exchange ends are brought back to the port of the written component and reported. *Decided 2026-12-13. Mapping: COMP-09. No case in Level Crossing nor in the official IFE.*

**MIG-7 — Non-root physical component of unset nature** (M). Written `BehaviorComponent`, or `NodeComponent` if it is an actor or contains nodes. Capella reports it (warning DWF_DC_34). *Decided 2026-11-25. Mapping: NODE. IFE: two, both behavior.*

**MIG-85 — Configuration item of kind NDICI** (M, R). Often a reuse, by name, of an item described elsewhere (Level Crossing: "Control board"). The migration does not guess the reuse: the item is written as it is (kind NDICI) and reported; reuse is expressed by a configuration item with several parts (CI-07). *Decided 2026-12-15. Mapping: CI-02, CI-07. Corpus: case 28.*

**MIG-83 — Replicable elements (REC/RPL)** (M, R). Each REC becomes a sub-package of "Replicable Elements" with one definition per root; the source elements of the REC become usages typed by these definitions, in their place; each RPL becomes a typed usage (root with a suffixed name), the links between roots being written again in each RPL. Deviations: an addition is written in the usage; a changed value is a redefinition (with `default` in the definition if an RPL changes it); an element of the REC missing from the RPL is inherited anyway and reported. Compliance modes are reported. A composed REC gives a definition containing usages. `REC_RPL` is handled as an RPL (REC-13); `GROUPING` is not translated (REC-15). Homonym roots of a REC (different perspectives): the second definition is renamed (MIG-9). *Decided 2026-12-13. Mapping: REC-*, ELEM-15. Corpus: V27.1 to V27.14. Not covered: roots other than components and functions; function ports in the definition (written in each usage).*

## 5. Functions and functional chains

**MIG-8 — Function without name** (T, R; see Annex A). Capella reports it (rule I_10). The prototype gives it a generated name, `'Function <n>'`, numbered among siblings, and reports it, so that the exchanges, ports, allocations and chains can designate it. *Decided 2026-12-12. Mapping: ELEM-02. Corpus: V08.20.*

**MIG-87 — Function packages inside a function** (M; T for the path writing). Capella allows them (ARCADIA-JLV). They are traversed like sub-functions for chains and exchanges; a function package with several roots indexes its exchanges and chains too. *Decided 2026-12-15. Mapping: FUNC-01, PKGM. To be added to the mapping.*

**MIG-17 — Control nodes of a functional chain** (T, see Annex A). Capella does not name them. The prototype names them `<kind> <n>` ("OR 1", "AND 2", "ITERATE 1"). An ITERATE node is written like an OR node: `merge` if it has one output, `decide` otherwise. *Decided 2026-12-11. Mapping: FC-12, FC-03.*

**MIG-91 — Sequence link end inside a referenced chain** (M; T for the path writing). When the end of a sequence link is in a referenced chain (`sourceReferenceHierarchy`, `targetReferenceHierarchy`), the end is the feature chain through the reference (`<referenced chain>.<element>`). *Decided 2026-12-15. Mapping: FC-03, FC-09. To be added to the mapping (FC, Tooling requirements).*

## 6. Exchanges, ports and interfaces

**MIG-10 — Operational interaction and communication mean** (M). Capella has no ports in the Operational Analysis. The migration generates function ports `out 'FOP <n>'` / `in 'FIP <n>'` (as Capella names ports) and, for a communication mean, component ports `'CP <n>'`. *Decided 2026-12-11. Mapping: FE-01 (Decisions).*

**MIG-15 — Component exchange without ports** (M). Capella tool "Component Exchange without ports" (reusable components, kind ASSEMBLY): the mapping always connects two ports, so a port `'CP <n>'` is generated on each side, as in MIG-10. *Decided 2026-12-11, confirmed 2026-12-13. Mapping: CE-01, CP-01.*

**MIG-11 — Exchange owned by a container that is not a common ancestor of its ends** (M). After functions or components have been moved, Capella can keep an exchange in its former container (IFE: 7 cases). A flow there cannot reach its ends. The exchange (or the `bind` of a delegation) is written in the closest common ancestor of its two ends. *Decided 2026-12-08. Mapping: FE-01, CE-08. To be added to the mapping: where a component exchange and a functional exchange are written.*

**MIG-47 — Physical links and component exchanges written in the package** (M; T for the qualification). Physical links between the system and an actor, which Capella stores in the system, are written in the `Structure` package (PHYS-03, same logic as MIG-11). *Decided 2026-12-15. Mapping: PHYS-03, PHYS-04.*

**MIG-13 — Names of the features of a component port** (M; T for the quoting). The feature is named after its exchange item in lowerCamelCase, with the suffix `In` or `Out` when the same item goes both ways. A direction declared without exchange item keeps the generic feature `in`/`out [0..*] : ExchangeItem`. *Decided 2026-12-08. Mapping: CP-02, CP-03.*

**MIG-102 — Port whose Capella orientation is not the one of its exchange items** (M, R). An UNSET port with exchange items, an IN port with an outgoing item, an OUT port with an incoming item: the direction is read on the exchange items; the declared direction keeps its generic feature (CP-02); the original orientation is lost and reported (the translation is not reversible). *Decided 2026-12-16. Mapping: CP-02. Corpus: V22I.19, V22I.20.*

**MIG-14 — Delegation carrying its own exchange items** (M, R). Capella accepts it; the mapping says that a delegation carries none. Each exchange item of the delegation becomes a feature of both ports when neither has it already; the bindings then come from the features. Direction `in` by default (Capella gives none to a delegation; to be confirmed on a real model). *Decided 2026-12-12. Mapping: CE-08. Corpus: V12.14.*

**MIG-76 — Delegation** (M, R). The `bind` are created from the component exchange of kind Delegation. When only one of the two ports has exchange items, the migration first adds the same features to the other port. Description, status and property values of the delegation are not kept (reported). See MIG-14. *Decided 2026-12-12. Mapping: CE-08.*

**MIG-99 — Port allocations** (M, R). A function port allocated to a component port is written `allocation : FunctionPortAllocation allocate <performed function>.<function port> to <component port>;` in the component that owns the port (CP-04); a component port allocated to a physical port is written `allocation : ComponentPortAllocation allocate <hosted component>.<port> to <physical port>;` in the component that owns the physical port (PHYS-02). When the function is performed by a sub-component of the port owner (IFE 23, Level Crossing 8), the model is degraded and outside the method (the port of the parent should be delegated to a port of the child): the allocation is written through the sub-component, `<sub-component>.<function>.<port>`, and reported (to be handled: delegate the port). When the function is performed neither by the component nor by one of its sub-components, it is reported. *Decided 2026-12-15, completed 2026-12-16. Mapping: CP-04, PHYS-02. Corpus: cases 12, 21, 22-modes-states, 23, 26.*

**MIG-75 — Exchange categories** (M, R). A category owned by a Capella component moves to the `Structure` package; a category without exchange is not kept, nor the property values of a category; each loss is reported. *Decided 2026-12-12. Mapping: FE-05.*

**MIG-18 — Interface nested in an interface** (M). Capella allows it (`cs::Interface.nestedInterfaces`). It is written as a nested interface, `item <name> : Interface` in the parent interface; a port refers to it by a feature chain. *Decided 2026-12-11. Mapping: IF-01.*

**MIG-19 — Component port that provides or requires interfaces** (M). No feature is derived from the interfaces (provided or required does not say who sends, and an exchange item allocation has no direction); only the `providedInterfaces` / `requiredInterfaces` lists are written. *Decided 2026-12-11. Mapping: CP-03, CP-06, IF-03. Level Crossing: 10 ports; IFE: 8.*

## 7. Realization

**MIG-72 — Direction of realizations** (M). The Capella trace has the realizing element as source; `allocate <realized> to <realizing>` goes the other way, so the migration swaps the ends. *Decided 2026-12-12. Mapping: REAL-01.*

**MIG-54 — Realization of a function port** (M, R; provisional). `information::PortRealization` (created by transitions, editable in Capella): nothing is written for now; one report entry per realized port. *Decided 2026-12-08, provisional until the open point OP-PORT-REAL is closed. Mapping: REAL-07.*

## 8. Data model and exchange items

**MIG-20 — Predefined Types package** (M). Only the predefined types that are used are kept, in the `Data` package of the perspective where Capella defines them. *Decided 2026-12-11. Mapping: DATA-16.*

**MIG-89 — Model types named like standard types** (M, R; T for the qualification). (1) A predefined-types package of an older Capella version is recognized by its content (at least five types, all named like predefined types; ARCADIA-JLV: "Predefined") and handled as "Predefined Types" (DATA-16). (2) A model type named like a standard type (`String`, `Boolean`, `Integer`, `Real`, `Natural`) that adds nothing (no bound, length, pattern, default value, property value nor constraint) is not written: its usages take the standard type (IFE: `Common::String`, `Common::Boolean`); reported (information). (3) A type with such a name that adds something keeps its name (see Annex A for the qualification of the standard type). *Decided 2026-12-15. Mapping: DATA-13 to DATA-16. Corpus: V22D.33.*

**MIG-21 — Excluded bounds** (M). `minInclusive` / `maxInclusive` (true by default on a type, false by default on a Capella property). An excluded bound is written `>` or `<`; an exclusion on an absent bound is ignored. Consequence: a property whose boxes the modeler never ticked is migrated with excluded bounds (literal reading of the model). *Decided 2026-12-08. Mapping: DATA-13, DATA-20.*

**MIG-68 — Numeric type whose `kind` and `discrete` contradict each other** (M, R). For example an INTEGER type that is not discrete: `kind` decides the standard type, `discrete` is not translated, and the contradiction is reported. *Decided 2026-12-11. Mapping: DATA-25, DATA-13.*

**MIG-90 — Cardinality typed "n", "N" or "-1"** (M). Capella cardinalities are free text; these values are written `*`. *Decided 2026-12-15. Mapping: DATA-09. ARCADIA-JLV.*

**MIG-33 — Null value of a type** (M). The lower bound of a property becomes 0 when the property or its type has a null value (DATA-21); the value that codes the absence is kept in the `doc` of the property or of the type. *Decided 2026-12-11, completed 2026-12-16. Mapping: DATA-21. Corpus: V22D.36.*

**MIG-34 — Default value of a type** (M). A SysML v2 definition has no default value: each property typed by a type that has a default value receives it. *Decided 2026-12-11. Mapping: DATA-11.*

**MIG-22 — Complex values** (M). Written as in DATA-19: `attribute <name> : <type> { :>> <property> = <value>; }`. *Decided 2026-12-11. Mapping: DATA-19.*

**MIG-32 — Capella unary operators** (M, R). NOT and POS are translated; SUC and PRE only on an integer operand (`x + 1`, `x - 1`); VAL and the other cases are not translated and are reported. *Decided 2026-12-11. Mapping: DATA-19.*

**MIG-24 — Collection of classes** (M). Not kept (a list is an attribute definition and cannot hold items): each property takes the class, the multiplicity and the order of the collection; when the property is `[1..1]`, the multiplicity of the collection is used. *Decided 2026-12-07. Mapping: DATA-17.*

**MIG-25 — Property typed by a class with an unset aggregation kind** (M). Written as a reference, `ref item` (DATA-05). *Decided 2026-12-11. Mapping: DATA-04, DATA-05.*

**MIG-26 — Property or exchange item element without type** (M). Written `attribute <name>;` (untyped). *Decided 2026-12-12. Mapping: DATA-03, EI-03.*

**MIG-27 — Domain elements of the Operational Analysis** (M, R). Not translated and reported (DATA-30). *Decided 2026-12-11. Mapping: DATA-01, DATA-30.*

**MIG-29 — Names of the ends of an association** (M). Capella does not name the two ends of the `connection def`: each is named after its class in lowerCamelCase (`passenger`, `seat`), with the homonym suffix for a reflexive association. *Decided 2026-12-11. Mapping: DATA-06. Corpus: V22D.32.*

**MIG-50 — Association navigable both ways** (M). Both roles are properties (DATA-05), and the association is kept as a `connection def` whose two ends each cross the property of the other class (`end item cabin : Cabin [1] crosses passenger.cabin;`). Since 2026-12-16 every association is written (DATA-06). *Decided 2026-12-08. Mapping: DATA-05, DATA-06. Corpus: V22D.31.*

**MIG-92 — Inconsistent association** (M, R). The navigable property is not owned by the class of the opposite role, or is not typed by the class of its end (ARCADIA-JLV: "Traceability"). The end is written without `crosses`; the loss is reported. A collection that is not kept (MIG-24) as the type of an end is replaced by its class. Capella validation does not report this case. *Decided 2026-12-15. Mapping: DATA-06.*

**MIG-30 — Return parameter of an operation** (M). The Capella name is kept: `return <name> : <type>;`. *Decided 2026-12-12. Mapping: DATA-23 (to be corrected accordingly).*

**MIG-97 — Enumeration that generalizes another one, abstract enumeration** (M, R). Capella accepts both; SysML v2 forbids them. The generalization and the abstract flag are not written; each enumeration keeps its own literals only (the model does not say whether the child extends or restricts the parent); reported (warning). *Decided 2026-12-15. Mapping: DATA-08. Corpus: V22D.34.*

**MIG-23 — ISQ quantity of a physical quantity or of a bounded type with a unit** (M). Taken from the standard unit (`Pa` gives `PressureValue`, `h` gives `DurationValue`, after SI.sysml), `ScalarQuantityValue` otherwise; a quantity without bound gets `doc /* Unit: <unit> */`. *Decided 2026-12-12. Mapping: DATA-27.*

**MIG-77 — Units** (M, R). A Capella unit (free text) is converted only if its name is exactly the symbol or the name of a unit of the standard libraries, case included (`mN` and `MN` differ). Any other unit is kept as it is (`MeasurementUnit` in `Data`, type `ScalarQuantityValue`). The unit of a physical quantity without value nor bound goes to the `doc` of the quantity. Converting kept units ("Hr" to `h`) is left to the modeler. The report lists each unit without correspondence, with the types and values that use it. *Decided 2026-12-12. Mapping: DATA-27.*

**MIG-78 (a), (b) — Data reports** (R). (a) Each realization of a class or type (not translated, DATA-28), with its two ends. (b) Each exchange carrying exchange items with different mechanisms (EI-02). *Decided 2026-12-12.*

## 9. Capabilities and missions

**MIG-46 — Mission packages and capability sub-packages** (M). Missions are written in `Capabilities` (MIS-01); each sub-package is written as a nested package, even empty. *Decided 2026-12-12. Mapping: CAP-01, MIS-01.*

## 10. Property values

**MIG-48 — Values not stored in the Capella file** (M). EMF omits default values: a numeric or Boolean property value without stored value is written with the value that Capella displays (0, 0.0, false). A stored 0 / 0.0 / false and an unstored value cannot be told apart. Standard types (`Integer`, `Real`, `String`, `Boolean`). *Decided 2026-12-11. Mapping: PV-01.*

**MIG-74 — Property values** (M). Capella property values have no unit and none is inferred. A group becomes an untyped attribute, a value outside a group a flat attribute. The enumeration type is written where the Capella project stores it (package or owning element). Progress statuses follow MIG-70. *Decided 2026-12-12. Mapping: PV-01 to PV-05.*

**MIG-95 — Property value on an enumeration** (M, R). The body of an `enum def` only accepts enumeration values and annotations: the property value is not written and the loss is reported. *Decided 2026-12-15. Mapping: PV-01 (a limitation sentence to be added).*

## 11. Views

**MIG-49 — Elements exposed by a view** (M; T for the qualification of the view type). The elements shown by a diagram are exposed; relations drawn as edges (allocations) are not exposed. *Decided 2026-12-11. Mapping: VIEW-02, VIEW-06.*

**MIG-65 — LAB view** (M). Exposes the elements of the diagram (VIEW-06), without the function ports. *Decided 2026-12-10. Mapping: VIEW-06.*

**MIG-51 — Diagram attached to a region** (M). A region alone is not an element in SysML v2 (MS-03): the view is written in the machine (`exhibit state`) or in the composite state that owns the region. *Decided 2026-12-11. Mapping: VIEW-05, MS-03.*

## 12. Modes and states

**MIG-35 — Machine without mode nor state** (M). Capella creates an empty state machine on each system; it is not written. *Decided 2026-12-08. Mapping: MS-01.*

**MIG-36 — Empty regions** (M). Capella creates a region in each mode or state; empty regions are ignored; one non-empty region gives direct states (MS-03); two or more give `parallel`. *Decided 2026-12-15. Mapping: MS-03.*

**MIG-63 — Machine without initial state** (M). Written without `entry`. *Decided 2026-12-10. Mapping: MS-01, MS-04.*

**MIG-37 — Choice** (M, R). One transition per branch from the source, named after the branch (otherwise after the incoming transition), with the incoming trigger and the guard of the branch. The realization of the incoming transition is lost. *Decided 2026-12-15. Mapping: MS-05.*

**MIG-44 — Initial state followed by a choice** (M). The initial transition has only one target: the choice becomes a state (`transition first start then 'Start type'; state 'Start type';`) and each branch a transition from that state, with its guard in `doc` (MIG-82). No branch is lost. *Decided 2026-12-08. Mapping: MS-04, MS-05.*

**MIG-38 — Names of the history emulation** (M). `enum def '<composite> Modes'` (or `States`) in `Structure`; attributes `'<composite> last'` and `'<composite> resuming'` in the part. A migration convention: neither the mapping nor SysML v2 names them. *Decided 2026-12-08. Mapping: MS-06.*

**MIG-100 — History and fork attributes, terminate** (M). Written with an initial value (`:=`), not a binding (`=`); terminate is a state `do action { terminate '<machine>'; }`. *Decided 2026-12-15. Mapping: MS-06, MS-16.*

**MIG-69 — Fork, join, terminate, entry and exit points** (M, R). Join: each source ends its region (`then done`) and a transition of the composite, without trigger, goes to the target of the join (reported if the sources do not cover all regions). Entry and exit points: transient states of the composite. A fork whose targets are the initial states of all regions of a parallel composite is a transition into the composite. A fork whose target is not the initial state of its region is emulated like a history (one `enum def '<composite> <region> States'` and one attribute `'<composite> <region> target'` per region, a Boolean `'<composite> forking'`, one `dispatch` state per region, the Boolean reset in the `exit` of the composite); the names are a migration convention. A fork whose targets are not direct states of distinct regions of one composite is not written and is reported. *Decided 2026-12-12. Mapping: MS-16.*

**MIG-39 — Several items or several triggers** (M, R). An exchange with several items: the transition accepts the first one and lists the others in `doc` (`Other items of …`). A transition with several triggers: one transition per trigger converted to `accept` (functional exchange, item, function); the first keeps the Capella name, the others are named `'<name> (2)'`… (same source, target and effect). Triggers kept as `doc` (time, change, operation, free text) are added to the `doc` of the first transition without creating a transition; if none is convertible, one transition with everything in `doc`. Guard, branch and effect stay on the first transition; a realizing transition of a next perspective realizes the first one only. *Decided 2026-12-08, refined 2026-12-11. Mapping: MS-08.*

**MIG-40 — Change and time events** (M, R). Capella only stores free text, which is not a SysML v2 expression: no `accept` is written; the text joins the `doc` of the first transition (MIG-39, MIG-82). *Decided 2026-12-08. Mapping: MS-13.*

**MIG-41 — Transition between two levels** (M; T for the dotted notation). A transition from a sub-state to a state of another composite is written in the common composite. *Decided 2026-12-11. Mapping: MS-07.*

**MIG-42 — Transition without name** (T, see Annex A).

**MIG-43 — Function available in a state that already launches it** (M, R). Not written as `perform [0..*]` when the state (or a parent state) already launches it (entry, do, exit) or already makes it available; reported (information). *Decided 2026-12-15. Mapping: MS-14.*

**MIG-45 — Item created for a realizing exchange or function** (M). The item created for an exchange or a function that realizes one of a previous perspective is the one created in that perspective; created items go to `Interfaces` of the perspective. *Decided 2026-12-12. Mapping: MS-08, MS-20.*

**MIG-78 (c), (d), (e) — Modes and states reports** (R). (c) History of a composite without initial state: first sub-state taken. (d) Realization of the initial transition: not translated. (e) Transitions without trigger, per machine, with the missing items. *Decided 2026-12-12.*

## 13. Scenarios

**MIG-60 — Scenario name and view** (M; T for the qualified lifeline). A scenario keeps its Capella name with its prefix (`'[ES] Read movement'`); the view of the diagram has the same name. *Decided 2026-12-10. Mapping: SC-01, SC-02, SC-21.*

**MIG-64 — Time order** (M). Taken from the order of the fragments in the `.capella` file (`ownedInteractionFragments`), checked to be the displayed order (case 26: OES, ES of 86 fragments, IS). *Decided 2026-12-10. Mapping: SC-09.*

**MIG-58 — Function on a lifeline that is not allocated to the component of the lifeline** (M, R). (a) Function allocated to a sub-component of the lifeline component (Level Crossing: 26 cases, up to two levels): the sub-component is declared again in the lifeline at each level. (b) Function allocated to another component (Level Crossing: 2 cases): degraded model (MIG-52), written as shown and reported. *Decided 2026-12-09. Mapping: SC-02, SC-04.*

**MIG-56 — Synchronous message** (M, R). Migrated as an ordinary message and reported. *Decided 2026-12-09. Mapping: SC-22.*

**MIG-62 — Return message** (M). For a component exchange message: native message without item (`'Cable 2 return'`); for an IS message: with the item of the call; for a functional exchange: the events of the call are written so that the return follows it. *Decided 2026-12-10. Mapping: SC-06 to SC-08.*

**MIG-57 — Fragments** (M, R). NEG: the content is not migrated, the fragment is reported. SEQ, STRICT, CRITICAL, ASSERT, IGNORE, CONSIDER, UNSET: content migrated flat, fragment reported. *Decided 2026-12-09. Mapping: SC-13.*

**MIG-61 — ALT fragment with a free-text guard** (M). `decide` with `then` without guard for the first operand and `else` for the second; the text in `doc` (MIG-82). *Decided 2026-12-10. Mapping: SC-10, SC-12.*

**MIG-59 — Elements not written** (M, R). Creation, destruction, timer, found or lost message, duration, pre- and post-condition, lifeline of shared data, of a role or of a configuration item: one report entry per element. *Decided 2026-12-09. Mapping: SC-23 to SC-31.*

**MIG-101 — Interface of a message** (M, R). When several interfaces shared by the two components hold the item of the message, the interface that Capella records cannot be deduced: reported (warning, message and interface named). *Decided 2026-12-15. Mapping: SC-35.*

**MIG-78 (f) — Scenario reports** (R). Synchronous messages, timers, durations, conditions, shared-data lifelines, content of NEG fragments (MIG-56, MIG-59).

## 14. Rules across sections

**MIG-82 — Free text where SysML v2 expects an expression** (M, R). Guard, event, condition or exchange context (MS-10, MS-13, SC-12, SC-19, FC-14, FC-08): the mapping gives the native form; the Capella text, which is not an expression, is kept in the `doc` of the element that carries it and reported. Where it goes: MS-10 and MS-13 in the `doc` of the transition; SC-12 in the `doc` of the decide/merge node; SC-19 in the `doc` of the flow; FC-14 in the `doc` of the node that splits (text of each branch) or of the succession; FC-08 in the `doc` of the flow of the link. *Decided 2026-12-13.*

**MIG-78 (g), (h) — Other reports** (R). (g) An actor contained in a component of the other nature, and other deviations from the decomposition rules: migrated as they are (MIG-52). (h) Nothing is reported for `final` and the other rarely used settings (DATA-24, DATA-29).

## 15. Migration report

The migration report must list, per element, what the modelers have to handle after the migration:

- **Triggers to complete** (MIG-40): each transition whose trigger is a change or time event, written without `accept` with its text in `doc`. A SysML v2 transition without `accept` fires when its source state completes, which changes the behaviour: the modeler must write the expression (`accept when`, `after`, `at`).
- **Transitions without trigger** (MIG-78 e): per machine, with the missing items.
- **Losses** (MIG-71, MIG-73, MIG-75, MIG-76, MIG-77, MIG-78, MIG-92, MIG-95, MIG-97, MIG-102…).
- **Renamings** (category N): each renamed element, with its old and new name (see MIG-53).
- **Deviations of an invalid Capella model** (MIG-52): each tolerated deviation, as a warning.

In the prototype, each report entry has a stable identifier, a rule, a severity (loss, to handle, renaming, information) and a number of occurrences, and a test fails when a case that exercises a rule marked R does not produce an entry of that rule with the expected severity. The bridge report is free to differ in form; it must keep these four pieces of information.

## Annex A — Rules due to the textual notation

The prototype writes SysML v2 text, where references are resolved by name. A tool that builds the model through services (references as object links) does not need these rules; the textual export of the model must solve the same problems.

| Rule | Kind | Rule as applied by the prototype |
|---|---|---|
| MIG-3 (part) | quoting | The model name is the Capella project name, between quotes. |
| MIG-8 | name for referencing | A function without name gets `'Function <n>'` so that exchanges, ports, allocations and chains can designate it. A model-based tool may leave it unnamed (or still name it for readability). |
| MIG-12 | resolution | A type named like a neighbouring usage (IFE: "Video Packets" is both an exchange and an exchange item) is written with its qualified name; qualification only when the simple name does not resolve or resolves to something else (neighbouring usage, sub-package not imported recursively, other perspective, `Structure` which does not import `Interfaces`); absolute path from the perspective root (`SA::…`). |
| MIG-16 | syntax | A name equal to a KerML or SysML v2 reserved word (`frame`, `snapshot`, `item`, `part`, `state`…) is quoted. |
| MIG-17 | name for referencing | Control nodes are named `<kind> <n>` so that successions can designate them. |
| MIG-28 | resolution | The migrated model imports the standard libraries at its top. |
| MIG-31 | name for referencing | A property or association role without name stays without name, unless a `connection def` or a constraint must designate it: it then takes the name of its type in lowerCamelCase, numbered if needed. |
| MIG-41 (part) | syntax | Source and target of a transition between two levels in dotted notation (`first on.idle`). |
| MIG-42 | name for referencing | A transition without name stays without name, unless a realization of a next perspective must designate it: it then gets a name from its source and target states (`'idle to tracking'`), numbered if needed (IFE: 24 cases). |
| MIG-47 (part) | resolution | A component exchange of the package allocated to a link written in a component is qualified `Structure::<name>` (a simple name can designate a homonym of the component). |
| MIG-49 (part) | resolution | A diagram named like its kind (`SAB`), or next to a view of that name, would designate itself as its type: the type is qualified `Arcadia::SAB`. Exposed elements by qualified name. |
| MIG-55 | resolution | Same for a scenario named "Scenario" (Capella default name): the type is qualified `Arcadia::Scenario`. |
| MIG-60 (part) | resolution | A lifeline of a component outside the package of the scenario is qualified (`Structure::User`). |
| MIG-67 | resolution | A root whose name is taken again by a descendant: paths starting from that name are qualified by the package (`Structure::'Control system'.…`). |
| MIG-74 (part) | resolution | Qualification of the property value type (as MIG-12). |
| MIG-84 | resolution | A view where an exposed element has the name of the first segment of another exposed element: `expose` imports the name and hides the segment; the exposed elements of that view are written with absolute paths. |
| MIG-87 (part) | syntax | In a path, `::` after a function package, `.` between usages. |
| MIG-88 | resolution | A package or element named like a perspective package: a path starting with that name is qualified `<perspective>::<top>::…`. |
| MIG-89 (part) | resolution | A standard type hidden by a model type of the same name is qualified `ScalarValues::<type>`. |
| MIG-91 (part) | syntax | The end in a referenced chain is written as a path, `<referenced chain>.<element>`. |
| MIG-98 (part) | resolution | The source of a dependency is designated by a name that resolves from its own body: qualified if a child of the source has the same name. |

## Annex B — Index by mapping section

| Mapping section | Rules |
|---|---|
| ArcadiaElement (ELEM) | MIG-4, 8, 9, 53, 70, 73, 81, 93, 98 |
| Default model structure (STRUCT), packages (PKG, PKGM) | MIG-1, 2, 3, 28, 67, 71, 87, 88 |
| Component, Node and Behavior (COMP, NODE) | MIG-6, 7, 94 |
| Function, function port (FUNC, FPORT) | MIG-8, 9, 10, 87 |
| Functional chain (FC) | MIG-17, 52, 82, 91 |
| Functional exchange (FE) | MIG-5, 10, 11, 75, 82 |
| Component exchange, component port, exchange allocation (CE, CP, EA) | MIG-11, 13, 14, 15, 19, 76, 99, 102 |
| Realization (REAL) | MIG-54, 72, 73 |
| Exchange item, interface (EI, IF) | MIG-12, 18, 19, 26, 78 |
| Requirements (REQ) | MIG-96 |
| Capability, mission (CAP, MIS) | MIG-46 |
| Property values (PV) | MIG-48, 70, 74, 95 |
| Views (VIEW) | MIG-49, 51, 65, 84 |
| Physical links and paths (PHYS) | MIG-47, 99 |
| Data model (DATA) | MIG-20 to 27, 29, 30, 31, 32, 33, 34, 50, 77, 78, 79, 89, 90, 92, 93, 97 |
| Modes and states (MS) | MIG-35 to 45, 51, 63, 69, 78, 82, 100 |
| Scenario (SC) | MIG-55 to 62, 64, 66, 78, 82, 101 |
| Replicable elements (REC) | MIG-83 |
| EPBS (CI) | MIG-85 |
| General | MIG-52, 80 |
