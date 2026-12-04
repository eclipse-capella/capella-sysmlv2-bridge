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

import static org.eclipse.capella.sysmlv2.bridge.mappings.tests.CapellaTestFixtures.componentExchange;
import static org.eclipse.capella.sysmlv2.bridge.mappings.tests.CapellaTestFixtures.functionalExchange;
import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertInstanceOf;
import static org.junit.jupiter.api.Assertions.assertSame;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.nio.file.Path;
import java.util.ArrayList;
import java.util.List;

import org.eclipse.capella.model.transverse.services.CommonQueryService;
import org.eclipse.capella.sysmlv2.bridge.application.CapellaForSysonResourceSet;
import org.eclipse.capella.sysmlv2.bridge.application.reporting.TemporarySysMLXmiExporterUtils;
import org.eclipse.capella.sysmlv2.bridge.mappings.CapellaMapperCatalog;
import org.eclipse.capella.sysmlv2.bridge.mappings.tests.CapellaTestFixtures.ComponentExchangeFixture;
import org.eclipse.capella.sysmlv2.bridge.mappings.tests.CapellaTestFixtures.FunctionalExchangeFixture;
import org.eclipse.capella.sysmlv2.bridge.mappings.tests.CapellaTestFixtures.Perspective;
import org.eclipse.emf.common.util.URI;
import org.eclipse.emf.ecore.EObject;
import org.eclipse.emf.ecore.InternalEObject;
import org.eclipse.syson.model.services.aql.ModelQueryAQLService;
import org.eclipse.syson.sysml.AllocationUsage;
import org.eclipse.syson.sysml.FlowUsage;
import org.eclipse.syson.sysml.InterfaceUsage;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.io.TempDir;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.EnumSource;
import org.obeonetwork.capella.sysmlv2.transformer.TransformationEngine;
import org.obeonetwork.capella.sysmlv2.transformer.mapping.MapperRegistry;
import org.obeonetwork.capella.sysmlv2.transformer.transformation.EObjectUtils;
import org.obeonetwork.capella.sysmlv2.transformer.transformation.TransformationResult;
import org.polarsys.capella.core.data.capellacore.CapellacoreFactory;
import org.polarsys.capella.core.data.fa.ComponentExchange;
import org.polarsys.capella.core.data.fa.ComponentExchangeFunctionalExchangeAllocation;
import org.polarsys.capella.core.data.fa.FaFactory;
import org.polarsys.capella.core.data.fa.FunctionalExchange;

class ComponentExchangeFunctionalExchangeAllocationMapperTest {
    private static final CommonQueryService QUERY = new CommonQueryService();

    private static final ModelQueryAQLService MODEL_QUERY = new ModelQueryAQLService();

    @ParameterizedTest
    @EnumSource(Perspective.class)
    void mapsAllocationBeforeItsDependencies(Perspective perspective) {
        var component = componentExchange(perspective);
        var function = functionalExchange(perspective, false);
        var allocation = allocation(component.exchange(), function.exchange());
        allocation.setDescription("Carries functional data");
        allocation.setId("allocation-id");
        var status = CapellacoreFactory.eINSTANCE.createEnumerationPropertyLiteral();
        status.setName("DRAFT");
        allocation.setStatus(status);
        var sourceCount = EObjectUtils.allContents(component.architecture()).size();

        var result = transform(component, function, List.of(allocation, allocation));

        var target = mappedAllocation(allocation, result);
        var exchange = mappedComponentExchange(component, result);
        var flow = assertInstanceOf(FlowUsage.class, result.traceability().lookupTarget(function.exchange()).orElseThrow());
        assertEquals(List.of(target), QUERY.getExchangeAllocations(exchange));
        assertEquals(List.of(flow), QUERY.getAllocatedFunctionalExchanges(exchange));
        assertSame(exchange, target.getOwner());
        assertSame(flow, MODEL_QUERY.getSourceAllocateEdge(target));
        assertSame(exchange, MODEL_QUERY.getTargetAllocateEdge(target));
        assertEquals("Carries functional data", QUERY.getArcadiaElementDescription(target));
        assertTrue(target.getAliasIds().contains("allocation-id"));
        assertEquals("tbd", QUERY.getStatus(target).getDeclaredName());
        assertEquals(sourceCount, EObjectUtils.allContents(component.architecture()).size());
        assertTrue(result.diagnostics().isEmpty(), result.diagnostics().toString());
    }

    @Test
    void preservesMultipleAllocationsAndTheirReferencesAfterReload(@TempDir Path output) {
        var component = componentExchange(Perspective.LOGICAL);
        var function = functionalExchange(Perspective.LOGICAL, false);
        var first = allocation(component.exchange(), function.exchange());
        first.setDescription("First description");
        var secondExchange = FaFactory.eINSTANCE.createFunctionalExchange();
        secondExchange.setName("Other data");
        secondExchange.setSource(function.exchange().getSource());
        secondExchange.setTarget(function.exchange().getTarget());
        function.source().getOwnedFunctionalExchanges().add(secondExchange);
        var second = allocation(component.exchange(), secondExchange);
        second.setDescription("Second description");
        var result = transform(component, function, List.of(first, second));
        assertTrue(result.diagnostics().isEmpty(), result.diagnostics().toString());
        assertEquals(2, QUERY.getExchangeAllocations(mappedComponentExchange(component, result)).size());

        var reloaded = TemporarySysMLXmiExporterUtils.exportAndReload(result.root(), result.root().eResource().getResourceSet(),
                output.resolve("exchange-allocations.sysml.xmi"));
        var exchange = EObjectUtils.allContents(reloaded).stream()
                .filter(InterfaceUsage.class::isInstance).map(InterfaceUsage.class::cast)
                .filter(candidate -> "Cable".equals(candidate.getDeclaredName())).findFirst().orElseThrow();
        var allocations = QUERY.getExchangeAllocations(exchange);
        assertEquals(List.of("First description", "Second description"), allocations.stream().map(QUERY::getArcadiaElementDescription).toList());
        assertEquals(List.of("Data flow", "Other data"), QUERY.getAllocatedFunctionalExchanges(exchange).stream()
                .map(FlowUsage::getDeclaredName).toList());
        allocations.forEach(allocation -> {
            assertSame(exchange, allocation.getOwner());
            assertSame(exchange, MODEL_QUERY.getTargetAllocateEdge(allocation));
            assertFalse(MODEL_QUERY.getSourceAllocateEdge(allocation).eIsProxy());
        });
    }

    @Test
    void rejectsDuplicateTargetsWithoutOverwritingFirstAllocationMetadata() {
        var component = componentExchange(Perspective.LOGICAL);
        var function = functionalExchange(Perspective.LOGICAL, false);
        var first = allocation(component.exchange(), function.exchange());
        first.setDescription("First description");
        var duplicate = allocation(component.exchange(), function.exchange());
        duplicate.setDescription("Duplicate description");

        var result = transform(component, function, List.of(first, duplicate));

        var target = mappedAllocation(first, result);
        assertEquals(List.of(target), QUERY.getExchangeAllocations(mappedComponentExchange(component, result)));
        assertEquals("First description", QUERY.getArcadiaElementDescription(target));
        assertRejected(duplicate, result);
    }

    @Test
    void rejectsMissingWronglyTypedAndInconsistentEndpoints() {
        var component = componentExchange(Perspective.LOGICAL);
        var function = functionalExchange(Perspective.LOGICAL, false);
        var missing = allocation(component.exchange(), null);
        var wrongType = allocation(component.exchange(), function.exchange());
        wrongType.setTargetElement(component.exchange());
        var wrongSource = allocation(component.exchange(), function.exchange());
        wrongSource.setSourceElement(function.exchange());
        var inconsistent = allocation(component.exchange(), function.exchange());
        inconsistent.setSourceElement(FaFactory.eINSTANCE.createComponentExchange());

        var result = transform(component, function, List.of(missing, wrongType, wrongSource, inconsistent));

        List.of(missing, wrongType, wrongSource, inconsistent).forEach(source -> assertRejected(source, result));
        assertTrue(QUERY.getExchangeAllocations(mappedComponentExchange(component, result)).isEmpty());
    }

    @Test
    void rejectsUnresolvedAndUnavailableDependencies() {
        var component = componentExchange(Perspective.LOGICAL);
        var function = functionalExchange(Perspective.LOGICAL, false);
        var proxy = FaFactory.eINSTANCE.createFunctionalExchange();
        ((InternalEObject) proxy).eSetProxyURI(URI.createURI("missing:/model#exchange"));
        var unresolved = allocation(component.exchange(), proxy);
        var outOfScope = allocation(component.exchange(), FaFactory.eINSTANCE.createFunctionalExchange());
        var failed = allocation(component.exchange(), function.exchange());
        function.exchange().setTarget(null);

        var result = transform(component, function, List.of(unresolved, outOfScope, failed));

        List.of(unresolved, outOfScope, failed).forEach(source -> assertRejected(source, result));
        assertTrue(QUERY.getExchangeAllocations(mappedComponentExchange(component, result)).isEmpty());
    }

    private static ComponentExchangeFunctionalExchangeAllocation allocation(ComponentExchange component, FunctionalExchange function) {
        var allocation = FaFactory.eINSTANCE.createComponentExchangeFunctionalExchangeAllocation();
        allocation.setSourceElement(component);
        allocation.setTargetElement(function);
        component.getOwnedComponentExchangeFunctionalExchangeAllocations().add(allocation);
        return allocation;
    }

    private static TransformationResult transform(ComponentExchangeFixture component, FunctionalExchangeFixture function,
            List<ComponentExchangeFunctionalExchangeAllocation> allocations) {
        var inputs = new ArrayList<EObject>(allocations);
        inputs.addAll(component.inputs());
        inputs.addAll(function.inputs());
        var model = new CapellaForSysonResourceSet("Exchange allocations");
        return new TransformationEngine(new MapperRegistry(CapellaMapperCatalog.createMappers()),
                model.getResourceSet()).transformAll(inputs, model.getDefaultStructure());
    }

    private static AllocationUsage mappedAllocation(ComponentExchangeFunctionalExchangeAllocation source, TransformationResult result) {
        return assertInstanceOf(AllocationUsage.class, result.traceability().lookupTarget(source).orElseThrow());
    }

    private static InterfaceUsage mappedComponentExchange(ComponentExchangeFixture fixture, TransformationResult result) {
        return assertInstanceOf(InterfaceUsage.class, result.traceability().lookupTarget(fixture.exchange()).orElseThrow());
    }

    private static void assertRejected(ComponentExchangeFunctionalExchangeAllocation source, TransformationResult result) {
        assertFalse(result.traceability().contains(source));
        assertTrue(result.traceability().isSkipped(source));
        assertTrue(result.diagnostics().stream().anyMatch(diagnostic -> diagnostic.source() == source), result.diagnostics().toString());
    }
}
