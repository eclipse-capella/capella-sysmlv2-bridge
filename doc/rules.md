# Rules

This is the list of the rules that the bridge must follow. To find a rule, search for its number, for example `COMP-08`: it is in this table, in the `@Rule` annotation of the code that implements it, and in the one of its tests.

| Status | Meaning |
|---|---|
| `covered` | Implemented and tested. |
| `gap` | Tested, but the bridge does not follow the rule yet. The description says what is missing. |
| `todo` | Not tested yet. |

`RuleRegistryIT` checks that this table matches the code. See [Testing the Migration Rules](migration-tests.adoc) to add or implement a rule.

## Mapping rules

They are described in the [mapping of the Arcadia library](https://github.com/eclipse-capella/arcadia-sysmlv2-lib/tree/87f1b4f/doc/mapping). Only the rules on components are listed for now. No test checks that this list is complete: compare it with the mapping when the version of the library changes.

| Rule | Status | Description | Implementation | Test |
|---|---|---|---|---|
| COMP-01 | covered | One component per Capella component, in every perspective | [EntityMapper](../eclipse/plugins/org.eclipse.capella.sysmlv2.bridge.mappings/src/org/eclipse/capella/sysmlv2/bridge/mappings/oa/EntityMapper.java), [LogicalComponentMapper](../eclipse/plugins/org.eclipse.capella.sysmlv2.bridge.mappings/src/org/eclipse/capella/sysmlv2/bridge/mappings/la/LogicalComponentMapper.java), [PhysicalComponentMapper](../eclipse/plugins/org.eclipse.capella.sysmlv2.bridge.mappings/src/org/eclipse/capella/sysmlv2/bridge/mappings/pa/PhysicalComponentMapper.java), [SystemComponentMapper](../eclipse/plugins/org.eclipse.capella.sysmlv2.bridge.mappings/src/org/eclipse/capella/sysmlv2/bridge/mappings/ctx/SystemComponentMapper.java) | [ComponentRuleTest](../eclipse/tests/org.eclipse.capella.sysmlv2.bridge.mappings.tests/src/org/eclipse/capella/sysmlv2/bridge/mappings/tests/ComponentRuleTest.java) |
| COMP-02 | covered | isActor | [FeatureMappingCatalog](../eclipse/plugins/org.eclipse.capella.sysmlv2.bridge.mappings/src/org/eclipse/capella/sysmlv2/bridge/mappings/FeatureMappingCatalog.java) | [ComponentRuleTest](../eclipse/tests/org.eclipse.capella.sysmlv2.bridge.mappings.tests/src/org/eclipse/capella/sysmlv2/bridge/mappings/tests/ComponentRuleTest.java) |
| COMP-03 | covered | isHuman | [FeatureMappingCatalog](../eclipse/plugins/org.eclipse.capella.sysmlv2.bridge.mappings/src/org/eclipse/capella/sysmlv2/bridge/mappings/FeatureMappingCatalog.java) | [ComponentRuleTest](../eclipse/tests/org.eclipse.capella.sysmlv2.bridge.mappings.tests/src/org/eclipse/capella/sysmlv2/bridge/mappings/tests/ComponentRuleTest.java) |
| COMP-04 | gap | Nature given by the type, see NODE-01 and NODE-02 | - | [ComponentRuleTest](../eclipse/tests/org.eclipse.capella.sysmlv2.bridge.mappings.tests/src/org/eclipse/capella/sysmlv2/bridge/mappings/tests/ComponentRuleTest.java) |
| COMP-05 | covered | Kind is not translated | [PhysicalComponentMapper](../eclipse/plugins/org.eclipse.capella.sysmlv2.bridge.mappings/src/org/eclipse/capella/sysmlv2/bridge/mappings/pa/PhysicalComponentMapper.java) | [ComponentRuleTest](../eclipse/tests/org.eclipse.capella.sysmlv2.bridge.mappings.tests/src/org/eclipse/capella/sysmlv2/bridge/mappings/tests/ComponentRuleTest.java) |
| COMP-06 | covered | Abstract is not translated | [FeatureMappingCatalog](../eclipse/plugins/org.eclipse.capella.sysmlv2.bridge.mappings/src/org/eclipse/capella/sysmlv2/bridge/mappings/FeatureMappingCatalog.java) | [ComponentRuleTest](../eclipse/tests/org.eclipse.capella.sysmlv2.bridge.mappings.tests/src/org/eclipse/capella/sysmlv2/bridge/mappings/tests/ComponentRuleTest.java) |
| COMP-07 | covered | Generalizations are not translated | [FeatureMappingCatalog](../eclipse/plugins/org.eclipse.capella.sysmlv2.bridge.mappings/src/org/eclipse/capella/sysmlv2/bridge/mappings/FeatureMappingCatalog.java) | [ComponentRuleTest](../eclipse/tests/org.eclipse.capella.sysmlv2.bridge.mappings.tests/src/org/eclipse/capella/sysmlv2/bridge/mappings/tests/ComponentRuleTest.java) |
| COMP-08 | covered | Allocated functions | [MapperUtils](../eclipse/plugins/org.eclipse.capella.sysmlv2.bridge.mappings/src/org/eclipse/capella/sysmlv2/bridge/mappings/MapperUtils.java) | [ComponentRuleTest](../eclipse/tests/org.eclipse.capella.sysmlv2.bridge.mappings.tests/src/org/eclipse/capella/sysmlv2/bridge/mappings/tests/ComponentRuleTest.java) |
| COMP-09 | covered | Sub-components | [EntityMapper](../eclipse/plugins/org.eclipse.capella.sysmlv2.bridge.mappings/src/org/eclipse/capella/sysmlv2/bridge/mappings/oa/EntityMapper.java), [LogicalComponentMapper](../eclipse/plugins/org.eclipse.capella.sysmlv2.bridge.mappings/src/org/eclipse/capella/sysmlv2/bridge/mappings/la/LogicalComponentMapper.java), [PhysicalComponentMapper](../eclipse/plugins/org.eclipse.capella.sysmlv2.bridge.mappings/src/org/eclipse/capella/sysmlv2/bridge/mappings/pa/PhysicalComponentMapper.java), [SystemComponentMapper](../eclipse/plugins/org.eclipse.capella.sysmlv2.bridge.mappings/src/org/eclipse/capella/sysmlv2/bridge/mappings/ctx/SystemComponentMapper.java) | [ComponentRuleTest](../eclipse/tests/org.eclipse.capella.sysmlv2.bridge.mappings.tests/src/org/eclipse/capella/sysmlv2/bridge/mappings/tests/ComponentRuleTest.java) |
| COMP-10 | covered | Roles are not translated | [EntityMapper](../eclipse/plugins/org.eclipse.capella.sysmlv2.bridge.mappings/src/org/eclipse/capella/sysmlv2/bridge/mappings/oa/EntityMapper.java) | [ComponentRuleTest](../eclipse/tests/org.eclipse.capella.sysmlv2.bridge.mappings.tests/src/org/eclipse/capella/sysmlv2/bridge/mappings/tests/ComponentRuleTest.java) |
| NODE-01 | gap | Node components are written as plain components | - | [ComponentRuleTest](../eclipse/tests/org.eclipse.capella.sysmlv2.bridge.mappings.tests/src/org/eclipse/capella/sysmlv2/bridge/mappings/tests/ComponentRuleTest.java) |
| NODE-02 | gap | Behavior components are written as plain components | - | [ComponentRuleTest](../eclipse/tests/org.eclipse.capella.sysmlv2.bridge.mappings.tests/src/org/eclipse/capella/sysmlv2/bridge/mappings/tests/ComponentRuleTest.java) |
| NODE-03 | covered | The physical root stays a plain component | [PhysicalComponentMapper](../eclipse/plugins/org.eclipse.capella.sysmlv2.bridge.mappings/src/org/eclipse/capella/sysmlv2/bridge/mappings/pa/PhysicalComponentMapper.java) | [ComponentRuleTest](../eclipse/tests/org.eclipse.capella.sysmlv2.bridge.mappings.tests/src/org/eclipse/capella/sysmlv2/bridge/mappings/tests/ComponentRuleTest.java) |
| PKG-05 | gap | Component packages are not created, their content goes to the enclosing component or Structure | - | [ComponentRuleTest](../eclipse/tests/org.eclipse.capella.sysmlv2.bridge.mappings.tests/src/org/eclipse/capella/sysmlv2/bridge/mappings/tests/ComponentRuleTest.java) |
| PKG-12 | covered | Interface packages owned by a component are not translated | [CapellaMapperCatalog](../eclipse/plugins/org.eclipse.capella.sysmlv2.bridge.mappings/src/org/eclipse/capella/sysmlv2/bridge/mappings/CapellaMapperCatalog.java) | [ComponentRuleTest](../eclipse/tests/org.eclipse.capella.sysmlv2.bridge.mappings.tests/src/org/eclipse/capella/sysmlv2/bridge/mappings/tests/ComponentRuleTest.java) |
| STRUCT-12 | covered | The root component is the system part of the default structure | [LogicalComponentMapper](../eclipse/plugins/org.eclipse.capella.sysmlv2.bridge.mappings/src/org/eclipse/capella/sysmlv2/bridge/mappings/la/LogicalComponentMapper.java), [PhysicalComponentMapper](../eclipse/plugins/org.eclipse.capella.sysmlv2.bridge.mappings/src/org/eclipse/capella/sysmlv2/bridge/mappings/pa/PhysicalComponentMapper.java), [SystemComponentMapper](../eclipse/plugins/org.eclipse.capella.sysmlv2.bridge.mappings/src/org/eclipse/capella/sysmlv2/bridge/mappings/ctx/SystemComponentMapper.java) | [ComponentRuleTest](../eclipse/tests/org.eclipse.capella.sysmlv2.bridge.mappings.tests/src/org/eclipse/capella/sysmlv2/bridge/mappings/tests/ComponentRuleTest.java) |
| STRUCT-13 | gap | The realizations between the roots are written twice: by the default structure and by the mapper | - | [ComponentRuleTest](../eclipse/tests/org.eclipse.capella.sysmlv2.bridge.mappings.tests/src/org/eclipse/capella/sysmlv2/bridge/mappings/tests/ComponentRuleTest.java) |
| REAL-01 | covered | Component realizations | [MapperUtils](../eclipse/plugins/org.eclipse.capella.sysmlv2.bridge.mappings/src/org/eclipse/capella/sysmlv2/bridge/mappings/MapperUtils.java) | [ComponentRuleTest](../eclipse/tests/org.eclipse.capella.sysmlv2.bridge.mappings.tests/src/org/eclipse/capella/sysmlv2/bridge/mappings/tests/ComponentRuleTest.java) |
| REAL-05 | covered | Transition traces are not translated | [CapellaMapperCatalog](../eclipse/plugins/org.eclipse.capella.sysmlv2.bridge.mappings/src/org/eclipse/capella/sysmlv2/bridge/mappings/CapellaMapperCatalog.java) | [ComponentRuleTest](../eclipse/tests/org.eclipse.capella.sysmlv2.bridge.mappings.tests/src/org/eclipse/capella/sysmlv2/bridge/mappings/tests/ComponentRuleTest.java) |
| ELEM-02 | covered | Names are kept as they are | [FeatureMappingCatalog](../eclipse/plugins/org.eclipse.capella.sysmlv2.bridge.mappings/src/org/eclipse/capella/sysmlv2/bridge/mappings/FeatureMappingCatalog.java) | [ComponentRuleTest](../eclipse/tests/org.eclipse.capella.sysmlv2.bridge.mappings.tests/src/org/eclipse/capella/sysmlv2/bridge/mappings/tests/ComponentRuleTest.java) |

## Migration rules

They are described in [Capella to SysML v2 migration rules](migration-rules.md).

| Rule | Status | Description | Implementation | Test |
|---|---|---|---|---|
| MIG-1 | covered | Root component name. The root component keeps its Capella name | [FeatureMappingCatalog](../eclipse/plugins/org.eclipse.capella.sysmlv2.bridge.mappings/src/org/eclipse/capella/sysmlv2/bridge/mappings/FeatureMappingCatalog.java) | [ComponentRuleTest](../eclipse/tests/org.eclipse.capella.sysmlv2.bridge.mappings.tests/src/org/eclipse/capella/sysmlv2/bridge/mappings/tests/ComponentRuleTest.java) |
| MIG-2 | todo | Root function name | - | - |
| MIG-3 | todo | Model name and short name | - | - |
| MIG-4 | gap | Sibling functions, components or function ports with the same name. They are not renamed | - | [ComponentRuleTest](../eclipse/tests/org.eclipse.capella.sysmlv2.bridge.mappings.tests/src/org/eclipse/capella/sysmlv2/bridge/mappings/tests/ComponentRuleTest.java) |
| MIG-5 | todo | Exchanges with the same name | - | - |
| MIG-6 | gap | Component typed by several parts (multipart mode). It is written once, but not reported | - | [ComponentRuleTest](../eclipse/tests/org.eclipse.capella.sysmlv2.bridge.mappings.tests/src/org/eclipse/capella/sysmlv2/bridge/mappings/tests/ComponentRuleTest.java) |
| MIG-7 | gap | Non-root physical component of unset nature. Written as a plain component | - | [ComponentRuleTest](../eclipse/tests/org.eclipse.capella.sysmlv2.bridge.mappings.tests/src/org/eclipse/capella/sysmlv2/bridge/mappings/tests/ComponentRuleTest.java) |
| MIG-8 | todo | Function without name | - | - |
| MIG-9 | todo | Port with the same name as a sub-function, a sub-component or an opposite port | - | - |
| MIG-10 | todo | Operational interaction and communication mean | - | - |
| MIG-11 | todo | Exchange owned by a container that is not a common ancestor of its ends | - | - |
| MIG-12 | todo | Type named like a neighbouring usage: qualified name | - | - |
| MIG-13 | todo | Names of the features of a component port | - | - |
| MIG-14 | todo | Delegation carrying its own exchange items | - | - |
| MIG-15 | todo | Component exchange without ports | - | - |
| MIG-16 | todo | Name equal to a reserved word: quoted | - | - |
| MIG-17 | todo | Control nodes of a functional chain | - | - |
| MIG-18 | todo | Interface nested in an interface | - | - |
| MIG-19 | todo | Component port that provides or requires interfaces | - | - |
| MIG-20 | todo | Predefined Types package | - | - |
| MIG-21 | todo | Excluded bounds | - | - |
| MIG-22 | todo | Complex values | - | - |
| MIG-23 | todo | ISQ quantity of a physical quantity or of a bounded type with a unit | - | - |
| MIG-24 | todo | Collection of classes | - | - |
| MIG-25 | todo | Property typed by a class with an unset aggregation kind | - | - |
| MIG-26 | todo | Property or exchange item element without type | - | - |
| MIG-27 | todo | Domain elements of the Operational Analysis | - | - |
| MIG-28 | todo | Standard libraries | - | - |
| MIG-29 | todo | Names of the ends of an association | - | - |
| MIG-30 | todo | Return parameter of an operation | - | - |
| MIG-31 | todo | Property or association role without name | - | - |
| MIG-32 | todo | Capella unary operators | - | - |
| MIG-33 | todo | Null value of a type | - | - |
| MIG-34 | todo | Default value of a type | - | - |
| MIG-35 | todo | Machine without mode nor state | - | - |
| MIG-36 | todo | Empty regions | - | - |
| MIG-37 | todo | Choice | - | - |
| MIG-38 | todo | Names of the history emulation | - | - |
| MIG-39 | todo | Several items or several triggers | - | - |
| MIG-40 | todo | Change and time events | - | - |
| MIG-41 | todo | Transition between two levels | - | - |
| MIG-42 | todo | Transition without name | - | - |
| MIG-43 | todo | Function available in a state that already launches it | - | - |
| MIG-44 | todo | Initial state followed by a choice | - | - |
| MIG-45 | todo | Item created for a realizing exchange or function | - | - |
| MIG-46 | todo | Mission packages and capability sub-packages | - | - |
| MIG-47 | todo | Physical links and component exchanges written in the package | - | - |
| MIG-48 | todo | Values not stored in the Capella file | - | - |
| MIG-49 | todo | Elements exposed by a view | - | - |
| MIG-50 | todo | Association navigable both ways | - | - |
| MIG-51 | todo | Diagram attached to a region | - | - |
| MIG-52 | gap | Invalid but saved Capella models. Invalid models are migrated, but the deviation is not reported | - | [ComponentRuleTest](../eclipse/tests/org.eclipse.capella.sysmlv2.bridge.mappings.tests/src/org/eclipse/capella/sysmlv2/bridge/mappings/tests/ComponentRuleTest.java) |
| MIG-53 | todo | Two naming modes. The two naming modes come with the renaming of MIG-4 | - | - |
| MIG-54 | todo | Realization of a function port | - | - |
| MIG-55 | todo | Scenario named like its type: qualified type | - | - |
| MIG-56 | todo | Synchronous message | - | - |
| MIG-57 | todo | Fragments | - | - |
| MIG-58 | todo | Function on a lifeline that is not allocated to the component of the lifeline | - | - |
| MIG-59 | todo | Elements not written | - | - |
| MIG-60 | todo | Scenario name and view | - | - |
| MIG-61 | todo | ALT fragment with a free-text guard | - | - |
| MIG-62 | todo | Return message | - | - |
| MIG-63 | todo | Machine without initial state | - | - |
| MIG-64 | todo | Time order | - | - |
| MIG-65 | todo | LAB view | - | - |
| MIG-66 | todo | Two scenarios with the same name in the same capability | - | - |
| MIG-67 | todo | Root whose name is taken again by a descendant: qualified path | - | - |
| MIG-68 | todo | Numeric type whose `kind` and `discrete` contradict each other | - | - |
| MIG-69 | todo | Fork, join, terminate, entry and exit points | - | - |
| MIG-70 | todo | Project-specific progress statuses | - | - |
| MIG-71 | todo | Interface, data and capability packages owned by a component. Moving the content of the packages owned by a component depends on interfaces and data | - | - |
| MIG-72 | todo | Direction of realizations | - | - |
| MIG-73 | todo | Transition traces. Report entry of the transition traces, to specify with the report | - | - |
| MIG-74 | todo | Property values | - | - |
| MIG-75 | todo | Exchange categories | - | - |
| MIG-76 | todo | Delegation | - | - |
| MIG-77 | todo | Units | - | - |
| MIG-78 | todo | Report entries for data, modes and states, scenarios and other sections | - | - |
| MIG-79 | todo | Non-navigable association role named like a property | - | - |
| MIG-80 | todo | Residual attributes of the Capella metamodel. Report entry of the residual attributes, to specify with the report | - | - |
| MIG-81 | todo | Constraint attached to an element | - | - |
| MIG-82 | todo | Free text where SysML v2 expects an expression | - | - |
| MIG-83 | todo | Replicable elements (REC/RPL) | - | - |
| MIG-84 | todo | View with exposed elements that hide each other: absolute paths | - | - |
| MIG-85 | todo | Configuration item of kind NDICI | - | - |
| MIG-87 | todo | Function packages inside a function | - | - |
| MIG-88 | todo | Element named like a perspective package: qualified path | - | - |
| MIG-89 | todo | Model types named like standard types | - | - |
| MIG-90 | todo | Cardinality typed "n", "N" or "-1" | - | - |
| MIG-91 | todo | Sequence link end inside a referenced chain | - | - |
| MIG-92 | todo | Inconsistent association | - | - |
| MIG-93 | todo | Two properties of a class, or two elements of an exchange item, with the same name | - | - |
| MIG-94 | gap | Two functions with the same name allocated to the same component. Two allocated functions with the same name are not renamed | - | [ComponentRuleTest](../eclipse/tests/org.eclipse.capella.sysmlv2.bridge.mappings.tests/src/org/eclipse/capella/sysmlv2/bridge/mappings/tests/ComponentRuleTest.java) |
| MIG-95 | todo | Property value on an enumeration | - | - |
| MIG-96 | todo | Requirements add-on | - | - |
| MIG-97 | todo | Enumeration that generalizes another one, abstract enumeration | - | - |
| MIG-98 | todo | Traces drawn by the modeler | - | - |
| MIG-99 | todo | Port allocations | - | - |
| MIG-100 | todo | History and fork attributes, terminate | - | - |
| MIG-101 | todo | Interface of a message | - | - |
| MIG-102 | todo | Port whose Capella orientation is not the one of its exchange items | - | - |
