/*******************************************************************************
 * Copyright (c) 2026 Obeo.
 * This program and the accompanying materials
 * are made available under the terms of the Eclipse Public License v2.0
 * which accompanies this distribution, and is available at
 * https://www.eclipse.org/legal/epl-2.0/
 *
 * SPDX-License-Identifier: EPL-2.0
 *
 * Contributors:
 *     Obeo - initial API and implementation
 *******************************************************************************/
package org.eclipse.capella.sysmlv2.bridge.mappings.tests;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertSame;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.util.List;
import java.util.stream.Stream;

import org.eclipse.capella.model.transverse.services.CommonQueryService;
import org.eclipse.capella.sysmlv2.bridge.application.CapellaForSysonResourceSet;
import org.eclipse.capella.sysmlv2.bridge.mappings.CapellaMapperCatalog;
import org.eclipse.capella.sysmlv2.bridge.mappings.Rule;
import org.eclipse.emf.ecore.EObject;
import org.eclipse.syson.sysml.AllocationUsage;
import org.eclipse.syson.sysml.Element;
import org.eclipse.syson.sysml.EndFeatureMembership;
import org.eclipse.syson.sysml.Feature;
import org.eclipse.syson.sysml.FeatureChaining;
import org.eclipse.syson.sysml.FeatureTyping;
import org.eclipse.syson.sysml.Package;
import org.eclipse.syson.sysml.PartUsage;
import org.eclipse.syson.sysml.PerformActionUsage;
import org.eclipse.syson.sysml.ReferenceSubsetting;
import org.eclipse.syson.sysml.Subsetting;
import org.junit.jupiter.api.BeforeAll;
import org.junit.jupiter.api.Test;
import org.obeonetwork.capella.sysmlv2.transformer.TransformationEngine;
import org.obeonetwork.capella.sysmlv2.transformer.mapping.MapperRegistry;
import org.obeonetwork.capella.sysmlv2.transformer.transformation.EObjectUtils;
import org.obeonetwork.capella.sysmlv2.transformer.transformation.TransformationResult;
import org.polarsys.capella.core.data.capellacommon.CapellacommonFactory;
import org.polarsys.capella.core.data.capellacore.CapellacoreFactory;
import org.polarsys.capella.core.data.cs.Component;
import org.polarsys.capella.core.data.cs.CsFactory;
import org.polarsys.capella.core.data.ctx.CtxFactory;
import org.polarsys.capella.core.data.ctx.SystemComponent;
import org.polarsys.capella.core.data.fa.AbstractFunction;
import org.polarsys.capella.core.data.fa.FaFactory;
import org.polarsys.capella.core.data.la.LaFactory;
import org.polarsys.capella.core.data.la.LogicalComponent;
import org.polarsys.capella.core.data.la.LogicalFunction;
import org.polarsys.capella.core.data.oa.Entity;
import org.polarsys.capella.core.data.oa.OaFactory;
import org.polarsys.capella.core.data.pa.PaFactory;
import org.polarsys.capella.core.data.pa.PhysicalComponent;
import org.polarsys.capella.core.data.pa.PhysicalComponentKind;
import org.polarsys.capella.core.data.pa.PhysicalComponentNature;

/**
 * Checks the rules that apply to components, one test for each rule or group of rules that cannot be told apart.
 *
 * Loading the standard libraries takes several seconds: all the variants are in one source model, transformed once.
 */
class ComponentRuleTest {

    private static final CommonQueryService QUERY = new CommonQueryService();

    // Operational Analysis
    private static final Entity OFFICE = entity("Office");
    private static final Entity HELP_DESK = entity("Help Desk");

    // System Analysis
    private static final SystemComponent SYSTEM = CtxFactory.eINSTANCE.createSystemComponent();
    private static final SystemComponent HUMAN_ACTOR = CtxFactory.eINSTANCE.createSystemComponent();
    private static final SystemComponent ACTOR = CtxFactory.eINSTANCE.createSystemComponent();

    // Logical Architecture
    private static final LogicalComponent LOGICAL_SYSTEM = logical("Control \"system\" l'été ");
    private static final LogicalComponent CONTROLLER = logical("Controller");
    private static final LogicalComponent WATCHDOG = logical("Watchdog");
    private static final LogicalComponent PACKAGED = logical("Packaged");
    private static final LogicalComponent SENSOR = logical("Sensor");
    private static final LogicalComponent HOMONYM = logical("Sensor");
    private static final LogicalComponent WHEEL = logical("Wheel");
    private static final LogicalComponent ABSTRACT_HOST = logical("Generic Host");
    private static final LogicalComponent SPECIFIC_HOST = logical("Specific Host");
    private static final LogicalFunction PROCESS = logicalFunction("Process");
    private static final LogicalFunction OTHER_PROCESS = logicalFunction("Process");

    // Physical Architecture
    private static final PhysicalComponent PHYSICAL_SYSTEM = physical("Physical System", PhysicalComponentNature.UNSET);
    private static final PhysicalComponent NODE = physical("Board", PhysicalComponentNature.NODE);
    private static final PhysicalComponent BEHAVIOR = physical("Firmware", PhysicalComponentNature.BEHAVIOR);
    private static final PhysicalComponent UNSET = physical("Unset", PhysicalComponentNature.UNSET);

    private static TransformationResult result;

    @BeforeAll
    static void transformAllVariants() {
        var model = new CapellaForSysonResourceSet("Components");
        var engine = new TransformationEngine(new MapperRegistry(CapellaMapperCatalog.createMappers()), model.getResourceSet());
        var sources = Stream.of(operationalAnalysis(), systemAnalysis(), logicalArchitecture(), physicalArchitecture())
                .flatMap(architecture -> EObjectUtils.allContents(architecture).stream())
                .toList();
        result = engine.transformAll(sources, model.getDefaultStructure());
    }

    @Test
    @Rule("COMP-01")
    void componentsOfEveryPerspectiveAreComponents() {
        for (var source : List.of(OFFICE, SYSTEM, LOGICAL_SYSTEM, PHYSICAL_SYSTEM, CONTROLLER)) {
            assertEquals("Arcadia::Component", type(part(source)), source.getName());
        }
    }

    @Test
    @Rule({ "COMP-02", "COMP-03" })
    void actorAndHumanFlagsAreIndependent() {
        assertTrue(QUERY.isComponentActor(part(ACTOR)));
        assertFalse(QUERY.isComponentHumanActor(part(ACTOR)));
        assertTrue(QUERY.isComponentActor(part(HUMAN_ACTOR)));
        assertTrue(QUERY.isComponentHumanActor(part(HUMAN_ACTOR)));
        assertFalse(QUERY.isComponentActor(part(CONTROLLER)));
        assertFalse(QUERY.isComponentHumanActor(part(WATCHDOG)));
    }

    @Test
    @Rule({ "COMP-04", "NODE-01" })
    void nodesAreNodeComponents() {
        KnownGap.of("COMP-04", () -> assertEquals("Arcadia::NodeComponent", type(part(NODE))));
        KnownGap.of("NODE-01", () -> assertEquals("Arcadia::NodeComponent", type(part(NODE))));
    }

    @Test
    @Rule("NODE-02")
    void behaviorsAreBehaviorComponents() {
        KnownGap.of("NODE-02", () -> assertEquals("Arcadia::BehaviorComponent", type(part(BEHAVIOR))));
    }

    @Test
    @Rule("NODE-03")
    void physicalRootHasNoNature() {
        assertEquals("Arcadia::Component", type(part(PHYSICAL_SYSTEM)));
    }

    @Test
    @Rule("MIG-7")
    void unsetNatureIsBehaviorByDefault() {
        KnownGap.of("MIG-7", () -> assertEquals("Arcadia::BehaviorComponent", type(part(UNSET))));
    }

    @Test
    @Rule("COMP-05")
    void kindIsNotTranslated() {
        assertFalse(ownedFeatures(part(NODE)).anyMatch(feature -> "kind".equals(feature.getName())));
    }

    @Test
    @Rule({ "COMP-06", "COMP-07" })
    void abstractAndGeneralizationsAreNotTranslated() {
        assertFalse(part(ABSTRACT_HOST).isIsAbstract());
        assertFalse(part(SPECIFIC_HOST).getOwnedRelationship().stream()
                .filter(Subsetting.class::isInstance)
                .anyMatch(subsetting -> ((Subsetting) subsetting).getSubsettedFeature() == part(ABSTRACT_HOST)));
    }

    @Test
    @Rule("COMP-08")
    void allocatedFunctionsArePerformed() {
        assertEquals(List.of(target(PROCESS), target(OTHER_PROCESS)),
                performs(part(CONTROLLER)).map(perform -> referenced(perform)).toList());
    }

    @Test
    @Rule("MIG-94")
    void allocatedFunctionsWithTheSameNameAreRenamed() {
        KnownGap.of("MIG-94", () -> assertEquals("Process (2)",
                performs(part(CONTROLLER)).map(Element::getDeclaredName).toList().getLast()));
    }

    @Test
    @Rule("COMP-09")
    void subComponentsAreNestedParts() {
        assertSame(part(OFFICE), part(HELP_DESK).getOwner());
        assertSame(part(LOGICAL_SYSTEM), part(CONTROLLER).getOwner());
        assertSame(part(CONTROLLER), part(WATCHDOG).getOwner());
        assertSame(part(PHYSICAL_SYSTEM), part(NODE).getOwner());
    }

    @Test
    @Rule("COMP-10")
    void rolesAreNotTranslated() {
        assertFalse(generated(Element.class).anyMatch(element -> "Support Role".equals(element.getDeclaredName())));
    }

    @Test
    @Rule("PKG-05")
    void componentPackagesAreKept() {
        assertTrue(EObjectUtils.toStream(part(LOGICAL_SYSTEM).eAllContents()).anyMatch(part(PACKAGED)::equals));
        KnownGap.of("PKG-05", () -> {
            assertTrue(part(PACKAGED).getOwner() instanceof Package);
            assertEquals("Electronics", part(PACKAGED).getOwner().getDeclaredName());
        });
    }

    @Test
    @Rule("PKG-12")
    void interfacePackagesOwnedByAComponentAreNotTranslated() {
        assertFalse(generated(Package.class).anyMatch(pkg -> "Local Interfaces".equals(pkg.getDeclaredName())));
    }

    @Test
    @Rule("STRUCT-12")
    void rootComponentsAreTheOnlySystemParts() {
        for (var root : List.of(SYSTEM, LOGICAL_SYSTEM, PHYSICAL_SYSTEM)) {
            assertEquals("Structure", part(root).getOwner().getDeclaredName());
        }
        assertFalse(generated(PartUsage.class).anyMatch(part -> "system".equals(part.getDeclaredName())
                && !"EPBS Architecture".equals(part.getOwner().getOwner().getDeclaredName())));
    }

    @Test
    @Rule({ "MIG-1", "ELEM-02" })
    void namesAreKept() {
        assertEquals("Control \"system\" l'été ", part(LOGICAL_SYSTEM).getDeclaredName());
        assertEquals("Watchdog", part(WATCHDOG).getDeclaredName());
    }

    @Test
    @Rule("STRUCT-13")
    void rootComponentsRealizeThePreviousPerspective() {
        assertTrue(realized(part(LOGICAL_SYSTEM)).contains(part(SYSTEM)));
        assertTrue(realized(part(PHYSICAL_SYSTEM)).contains(part(LOGICAL_SYSTEM)));
        KnownGap.of("STRUCT-13", () -> assertEquals(1, realized(part(LOGICAL_SYSTEM)).size()));
    }

    @Test
    @Rule("REAL-01")
    void componentRealizationsAreTranslated() {
        assertEquals(List.of(part(SENSOR)), realized(part(BEHAVIOR)));
    }

    @Test
    @Rule("REAL-05")
    void transitionTracesAreNotRealizations() {
        assertEquals(List.of(), realized(part(NODE)));
    }

    @Test
    @Rule("MIG-4")
    void siblingHomonymsAreRenamed() {
        assertEquals("Sensor", part(SENSOR).getDeclaredName());
        KnownGap.of("MIG-4", () -> assertEquals("Sensor (2)", part(HOMONYM).getDeclaredName()));
    }

    @Test
    @Rule("MIG-6")
    void componentWithSeveralPartsIsWrittenOnceAndReported() {
        assertEquals(1, generated(PartUsage.class).filter(part -> "Wheel".equals(part.getDeclaredName())).count());
        KnownGap.of("MIG-6", () -> assertTrue(isReported(WHEEL)));
    }

    @Test
    @Rule("MIG-52")
    void invalidHumanDecompositionIsMigratedAndReported() {
        assertSame(part(HUMAN_ACTOR), part((Component) HUMAN_ACTOR.getOwnedSystemComponents().getFirst()).getOwner());
        KnownGap.of("MIG-52", () -> assertTrue(isReported(HUMAN_ACTOR)));
    }

    private static EObject operationalAnalysis() {
        var analysis = OaFactory.eINSTANCE.createOperationalAnalysis();
        var entities = OaFactory.eINSTANCE.createEntityPkg();
        analysis.setOwnedEntityPkg(entities);
        entities.getOwnedEntities().add(OFFICE);
        OFFICE.getOwnedEntities().add(HELP_DESK);
        var roles = OaFactory.eINSTANCE.createRolePkg();
        var role = OaFactory.eINSTANCE.createRole();
        role.setName("Support Role");
        roles.getOwnedRoles().add(role);
        analysis.setOwnedRolePkg(roles);
        return analysis;
    }

    private static EObject systemAnalysis() {
        var analysis = CtxFactory.eINSTANCE.createSystemAnalysis();
        var components = CtxFactory.eINSTANCE.createSystemComponentPkg();
        analysis.setOwnedSystemComponentPkg(components);
        SYSTEM.setName("System");
        ACTOR.setName("Computer");
        ACTOR.setActor(true);
        HUMAN_ACTOR.setName("Operator");
        HUMAN_ACTOR.setActor(true);
        HUMAN_ACTOR.setHuman(true);
        var invalid = CtxFactory.eINSTANCE.createSystemComponent();
        invalid.setName("Assistant");
        invalid.setActor(true);
        HUMAN_ACTOR.getOwnedSystemComponents().add(invalid);
        components.getOwnedSystemComponents().addAll(List.of(SYSTEM, ACTOR, HUMAN_ACTOR));
        return analysis;
    }

    private static EObject logicalArchitecture() {
        var architecture = LaFactory.eINSTANCE.createLogicalArchitecture();
        var functions = LaFactory.eINSTANCE.createLogicalFunctionPkg();
        var rootFunction = logicalFunction("Root Logical Function");
        var group = logicalFunction("Group");
        architecture.setOwnedFunctionPkg(functions);
        functions.getOwnedLogicalFunctions().add(rootFunction);
        rootFunction.getOwnedFunctions().addAll(List.of(PROCESS, group));
        group.getOwnedFunctions().add(OTHER_PROCESS);

        var components = LaFactory.eINSTANCE.createLogicalComponentPkg();
        architecture.setOwnedLogicalComponentPkg(components);
        components.getOwnedLogicalComponents().add(LOGICAL_SYSTEM);
        LOGICAL_SYSTEM.getOwnedLogicalComponents().addAll(List.of(CONTROLLER, SENSOR, HOMONYM, WHEEL, ABSTRACT_HOST, SPECIFIC_HOST));
        CONTROLLER.getOwnedLogicalComponents().add(WATCHDOG);
        allocate(CONTROLLER, PROCESS);
        allocate(CONTROLLER, OTHER_PROCESS);
        realize(LOGICAL_SYSTEM, SYSTEM);

        var electronics = LaFactory.eINSTANCE.createLogicalComponentPkg();
        electronics.setName("Electronics");
        electronics.getOwnedLogicalComponents().add(PACKAGED);
        LOGICAL_SYSTEM.getOwnedLogicalComponentPkgs().add(electronics);

        var interfaces = CsFactory.eINSTANCE.createInterfacePkg();
        interfaces.setName("Local Interfaces");
        CONTROLLER.setOwnedInterfacePkg(interfaces);

        for (var name : List.of("Wheel", "Second Wheel")) {
            var part = CsFactory.eINSTANCE.createPart(name);
            part.setAbstractType(WHEEL);
            LOGICAL_SYSTEM.getOwnedFeatures().add(part);
        }

        ABSTRACT_HOST.setAbstract(true);
        var generalization = CapellacoreFactory.eINSTANCE.createGeneralization();
        generalization.setSuper(ABSTRACT_HOST);
        generalization.setSub(SPECIFIC_HOST);
        SPECIFIC_HOST.getOwnedGeneralizations().add(generalization);
        return architecture;
    }

    private static EObject physicalArchitecture() {
        var architecture = PaFactory.eINSTANCE.createPhysicalArchitecture();
        var components = PaFactory.eINSTANCE.createPhysicalComponentPkg();
        architecture.setOwnedPhysicalComponentPkg(components);
        components.getOwnedPhysicalComponents().add(PHYSICAL_SYSTEM);
        PHYSICAL_SYSTEM.getOwnedPhysicalComponents().addAll(List.of(NODE, BEHAVIOR, UNSET));
        NODE.setKind(PhysicalComponentKind.HARDWARE);
        realize(PHYSICAL_SYSTEM, LOGICAL_SYSTEM);
        realize(BEHAVIOR, SENSOR);
        var transition = CapellacommonFactory.eINSTANCE.createTransfoLink();
        transition.setSourceElement(NODE);
        transition.setTargetElement(CONTROLLER);
        NODE.getOwnedTraces().add(transition);
        return architecture;
    }

    private static Entity entity(String name) {
        var entity = OaFactory.eINSTANCE.createEntity();
        entity.setName(name);
        return entity;
    }

    private static LogicalComponent logical(String name) {
        var component = LaFactory.eINSTANCE.createLogicalComponent();
        component.setName(name);
        return component;
    }

    private static LogicalFunction logicalFunction(String name) {
        var function = LaFactory.eINSTANCE.createLogicalFunction();
        function.setName(name);
        return function;
    }

    private static PhysicalComponent physical(String name, PhysicalComponentNature nature) {
        var component = PaFactory.eINSTANCE.createPhysicalComponent();
        component.setName(name);
        component.setNature(nature);
        return component;
    }

    private static void allocate(Component component, AbstractFunction function) {
        var allocation = FaFactory.eINSTANCE.createComponentFunctionalAllocation();
        allocation.setSourceElement(component);
        allocation.setTargetElement(function);
        component.getOwnedFunctionalAllocation().add(allocation);
    }

    private static void realize(Component component, Component realized) {
        var realization = CsFactory.eINSTANCE.createComponentRealization();
        realization.setSourceElement(component);
        realization.setTargetElement(realized);
        component.getOwnedComponentRealizations().add(realization);
    }

    private static EObject target(EObject source) {
        return result.traceability().lookupTarget(source).orElseThrow();
    }

    private static PartUsage part(Component source) {
        return (PartUsage) target(source);
    }

    private static boolean isReported(EObject source) {
        return result.diagnostics().stream().anyMatch(diagnostic -> diagnostic.source() == source);
    }

    private static <T extends Element> Stream<T> generated(Class<T> type) {
        return EObjectUtils.toStream(result.root().eAllContents()).filter(type::isInstance).map(type::cast);
    }

    private static Stream<Feature> ownedFeatures(Element owner) {
        return owner.getOwnedElement().stream().filter(Feature.class::isInstance).map(Feature.class::cast);
    }

    private static Stream<PerformActionUsage> performs(PartUsage part) {
        return ownedFeatures(part).filter(PerformActionUsage.class::isInstance).map(PerformActionUsage.class::cast);
    }

    private static String type(Feature feature) {
        return feature.getOwnedRelationship().stream()
                .filter(FeatureTyping.class::isInstance)
                .map(typing -> ((FeatureTyping) typing).getType().getQualifiedName())
                .findFirst().orElse(null);
    }

    private static List<Feature> realized(PartUsage part) {
        return ownedFeatures(part)
                .filter(AllocationUsage.class::isInstance)
                .filter(allocation -> "Arcadia::Realization".equals(type(allocation)))
                .flatMap(allocation -> allocation.getOwnedRelationship().stream())
                .filter(EndFeatureMembership.class::isInstance)
                .flatMap(membership -> membership.getOwnedRelatedElement().stream())
                .map(end -> referenced((Feature) end))
                .filter(end -> end != null && end != part && !"self".equals(end.getName()))
                .toList();
    }

    /** Returns the feature designated by a reference, or by the last segment of its feature chain. */
    private static Feature referenced(Feature reference) {
        var feature = reference.getOwnedRelationship().stream()
                .filter(ReferenceSubsetting.class::isInstance)
                .map(subsetting -> ((ReferenceSubsetting) subsetting).getReferencedFeature())
                .findFirst().orElse(null);
        if (feature == null) {
            return null;
        }
        var chain = feature.getOwnedRelationship().stream()
                .filter(FeatureChaining.class::isInstance)
                .map(chaining -> ((FeatureChaining) chaining).getChainingFeature())
                .toList();
        return chain.isEmpty() ? feature : chain.getLast();
    }
}
