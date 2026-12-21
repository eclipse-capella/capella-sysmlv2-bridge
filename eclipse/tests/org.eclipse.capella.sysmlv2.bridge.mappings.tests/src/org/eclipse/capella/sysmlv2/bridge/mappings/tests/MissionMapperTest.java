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
import static org.junit.jupiter.api.Assertions.assertInstanceOf;
import static org.junit.jupiter.api.Assertions.assertSame;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.util.List;

import org.eclipse.capella.model.transverse.services.CommonCreationService;
import org.eclipse.capella.model.transverse.services.CommonQueryService;
import org.eclipse.capella.sysmlv2.bridge.application.CapellaForSysonResourceSet;
import org.eclipse.capella.sysmlv2.bridge.application.reporting.TransformationInstanceAnalyzer;
import org.eclipse.capella.sysmlv2.bridge.application.transformation.ModelTransformationUtils;
import org.eclipse.capella.sysmlv2.bridge.mappings.ArcadiaNames;
import org.eclipse.capella.sysmlv2.bridge.mappings.CapellaMapperCatalog;
import org.eclipse.capella.sysmlv2.bridge.mappings.ctx.MissionMapper;
import org.eclipse.emf.common.util.URI;
import org.eclipse.emf.ecore.resource.impl.ResourceImpl;
import org.eclipse.syson.sysml.OccurrenceUsage;
import org.eclipse.syson.sysml.SysmlFactory;
import org.junit.jupiter.api.Test;
import org.obeonetwork.capella.sysmlv2.transformer.diagnostic.DiagnosticSeverity;
import org.obeonetwork.capella.sysmlv2.transformer.reporting.AlignmentStatus;
import org.obeonetwork.capella.sysmlv2.transformer.reporting.TransformationCoverageAnalyzer;
import org.obeonetwork.capella.sysmlv2.transformer.reporting.TransformationInstanceReport.ElementMappingOutcome;
import org.obeonetwork.capella.sysmlv2.transformer.transformation.TransformationContext;
import org.polarsys.capella.core.data.ctx.Capability;
import org.polarsys.capella.core.data.ctx.CtxFactory;
import org.polarsys.capella.core.data.ctx.CtxPackage;
import org.polarsys.capella.core.data.ctx.Mission;
import org.polarsys.capella.core.data.ctx.SystemAnalysis;
import org.polarsys.capella.core.data.ctx.SystemComponent;

class MissionMapperTest {
    @Test
    void mapsNestedMissionWithCapabilitiesComponentsAndActor() {
        var fixture = fixture();
        var resource = new ResourceImpl(URI.createURI("test:/mission.capella"));
        resource.getContents().add(fixture.architecture());
        var transformation = ModelTransformationUtils.transform(fixture.architecture(), "Mission");
        var result = transformation.result();
        var target = assertInstanceOf(OccurrenceUsage.class, result.traceability().lookupTarget(fixture.mission()).orElseThrow());
        var structure = transformation.targetModel().getDefaultStructure();
        assertSame(structure.systemAnalysis().capabilitiesPackage(), target.getOwner());
        assertTrue(target.getType().stream().anyMatch(type -> ArcadiaNames.MISSION.equals(type.getQualifiedName())));
        assertEquals("Provide Interface to User", target.getDeclaredName());
        var query = new CommonQueryService();
        assertEquals("Support the user", query.getArcadiaElementDescription(target));
        assertEquals(List.of(result.traceability().lookupTarget(fixture.capability()).orElseThrow()),
                query.getFeatureReferenceValue(target, CommonQueryService.ARCADIA_EXPLOITED_CAPABILITIES));
        assertEquals(List.of(result.traceability().lookupTarget(fixture.component()).orElseThrow(),
                result.traceability().lookupTarget(fixture.actor()).orElseThrow()),
                query.getFeatureReferenceValue(target, CommonQueryService.ARCADIA_INVOLVED_COMPONENTS));
        assertTrue(fixture.mission().getOwnedCapabilityExploitations().stream().allMatch(result.traceability()::isMapped));
        assertTrue(fixture.mission().getOwnedMissionInvolvements().stream().allMatch(result.traceability()::isMapped));
        assertTrue(result.diagnostics().isEmpty(), result.diagnostics().toString());

        var meta = TransformationCoverageAnalyzer.analyze(List.of(CtxPackage.eINSTANCE), List.of(new MissionMapper()),
                List.of(), List.of(), null);
        assertTrue(meta.implementedTypes().contains(CtxPackage.Literals.CAPABILITY_EXPLOITATION));
        assertTrue(meta.implementedTypes().contains(CtxPackage.Literals.MISSION_INVOLVEMENT));
        var report = TransformationInstanceAnalyzer.analyze(transformation, meta);
        var links = report.elements().stream().filter(element -> element.sourceType() == CtxPackage.Literals.CAPABILITY_EXPLOITATION
                || element.sourceType() == CtxPackage.Literals.MISSION_INVOLVEMENT).toList();
        assertEquals(5, links.size());
        assertTrue(links.stream().allMatch(element -> element.status() == ElementMappingOutcome.MAPPED));
    }

    @Test
    void rejectsUnresolvedAndWronglyTypedReferencesWithoutLosingValidOnes() {
        for (var status : List.of("missing", "failed", "skipped", "wrong type", "null")) {
            var fixture = fixture();
            var model = new CapellaForSysonResourceSet("Mission");
            var context = new TransformationContext(model.getDefaultStructure());
            var creation = new CommonCreationService();
            var perspective = context.modelStructure().systemAnalysis();
            var capabilityTarget = creation.createCapability(perspective.capabilitiesPackage());
            var componentTarget = creation.createComponent(perspective.structurePackage());
            var actorTarget = creation.createComponent(perspective.structurePackage());
            context.traceability().register(fixture.capability(), capabilityTarget);
            context.traceability().register(fixture.component(), componentTarget);
            context.traceability().register(fixture.actor(), actorTarget);
            var missingCapability = CtxFactory.eINSTANCE.createCapability();
            var missingComponent = CtxFactory.eINSTANCE.createSystemComponent();
            var exploitation = CtxFactory.eINSTANCE.createCapabilityExploitation();
            var involvement = CtxFactory.eINSTANCE.createMissionInvolvement();
            if (!status.equals("null")) {
                exploitation.setCapability(missingCapability);
                involvement.setInvolved(missingComponent);
            }
            fixture.mission().getOwnedCapabilityExploitations().add(exploitation);
            fixture.mission().getOwnedMissionInvolvements().add(involvement);
            for (var missing : List.of(missingCapability, missingComponent)) {
                if (status.equals("failed")) {
                    context.traceability().unregister(missing);
                } else if (status.equals("skipped")) {
                    context.traceability().skip(missing);
                } else if (status.equals("wrong type")) {
                    context.traceability().register(missing, SysmlFactory.eINSTANCE.createAttributeUsage());
                }
            }
            var mapper = new MissionMapper();
            mapper.createAndRegister(fixture.mission(), context);
            mapper.mapFeatures(fixture.mission(), context);
            var target = assertInstanceOf(OccurrenceUsage.class, context.traceability().lookupTarget(fixture.mission()).orElseThrow());
            var query = new CommonQueryService();
            assertEquals(List.of(capabilityTarget), query.getFeatureReferenceValue(target, CommonQueryService.ARCADIA_EXPLOITED_CAPABILITIES), status);
            assertEquals(List.of(componentTarget, actorTarget),
                    query.getFeatureReferenceValue(target, CommonQueryService.ARCADIA_INVOLVED_COMPONENTS), status);
            assertFalse(context.traceability().isMapped(exploitation), status);
            assertFalse(context.traceability().isMapped(involvement), status);
            assertTrue(context.traceability().isExcluded(exploitation), status);
            assertTrue(context.traceability().isExcluded(involvement), status);
            var diagnostics = context.diagnostics().collect();
            assertEquals(2, diagnostics.size(), status + diagnostics);
            assertTrue(diagnostics.stream().allMatch(value -> value.severity() == DiagnosticSeverity.ERROR), status);
            assertTrue(diagnostics.stream().anyMatch(value -> value.message().contains("exploitedCapab")), status);
            assertTrue(diagnostics.stream().anyMatch(value -> value.message().contains("involvedComponents")), status);
        }
    }

    @Test
    void mapsMissionWithoutReferences() {
        var fixture = fixture();
        fixture.mission().getOwnedCapabilityExploitations().clear();
        fixture.mission().getOwnedMissionInvolvements().clear();
        var context = new TransformationContext(new CapellaForSysonResourceSet("Mission").getDefaultStructure());
        var mapper = new MissionMapper();
        mapper.createAndRegister(fixture.mission(), context);
        mapper.mapFeatures(fixture.mission(), context);
        var target = assertInstanceOf(OccurrenceUsage.class, context.traceability().lookupTarget(fixture.mission()).orElseThrow());
        var query = new CommonQueryService();
        assertTrue(query.getFeatureReferenceValue(target, CommonQueryService.ARCADIA_EXPLOITED_CAPABILITIES).isEmpty());
        assertTrue(query.getFeatureReferenceValue(target, CommonQueryService.ARCADIA_INVOLVED_COMPONENTS).isEmpty());
        assertTrue(context.diagnostics().collect().isEmpty(), context.diagnostics().collect().toString());
    }

    @Test
    void reportsMissionWithoutSystemAnalysis() {
        var mission = CtxFactory.eINSTANCE.createMission();
        var context = new TransformationContext(new CapellaForSysonResourceSet("Mission").getDefaultStructure());
        new MissionMapper().createAndRegister(mission, context);
        assertTrue(context.traceability().lookupTarget(mission).isEmpty());
        assertTrue(context.diagnostics().collect().stream()
                .anyMatch(value -> value.severity() == DiagnosticSeverity.ERROR && value.message().contains("owning architecture")));
    }

    @Test
    void missionAlignmentIncludesBothOwnedRelationships() {
        var alignments = CapellaMapperCatalog.getAlignmentCatalog().stream()
                .filter(value -> value.sourceType() == CtxPackage.Literals.MISSION).toList();
        assertEquals(1, alignments.size());
        var alignment = alignments.getFirst();
        assertEquals(AlignmentStatus.CONFIRMED, alignment.status());
        assertEquals(ArcadiaNames.MISSION, alignment.target());
        assertTrue(alignment.featureAlignments().stream().anyMatch(value -> value.sourceFeature().equals("ownedCapabilityExploitations")
                && value.target().equals(ArcadiaNames.MISSION_EXPLOITED_CAPABILITIES)));
        assertTrue(alignment.featureAlignments().stream().anyMatch(value -> value.sourceFeature().equals("ownedMissionInvolvements")
                && value.target().equals(ArcadiaNames.MISSION_INVOLVED_COMPONENTS)));
    }

    private static Fixture fixture() {
        var architecture = CtxFactory.eINSTANCE.createSystemAnalysis();
        var root = CtxFactory.eINSTANCE.createMissionPkg();
        architecture.setOwnedMissionPkg(root);
        var nested = CtxFactory.eINSTANCE.createMissionPkg();
        root.getOwnedMissionPkgs().add(nested);
        var mission = CtxFactory.eINSTANCE.createMission();
        mission.setName("Provide Interface to User");
        mission.setDescription("Support the user");
        nested.getOwnedMissions().add(mission);
        var capabilities = CtxFactory.eINSTANCE.createCapabilityPkg();
        architecture.setOwnedAbstractCapabilityPkg(capabilities);
        var capability = CtxFactory.eINSTANCE.createCapability();
        capability.setName("Move Cursor on Screen");
        capabilities.getOwnedCapabilities().add(capability);
        var components = CtxFactory.eINSTANCE.createSystemComponentPkg();
        architecture.setOwnedSystemComponentPkg(components);
        var component = CtxFactory.eINSTANCE.createSystemComponent();
        component.setName("Computer");
        components.getOwnedSystemComponents().add(component);
        var actor = CtxFactory.eINSTANCE.createSystemComponent();
        actor.setName("Computer User");
        actor.setActor(true);
        components.getOwnedSystemComponents().add(actor);
        for (int index = 0; index < 2; index++) {
            var exploitation = CtxFactory.eINSTANCE.createCapabilityExploitation();
            exploitation.setCapability(capability);
            mission.getOwnedCapabilityExploitations().add(exploitation);
        }
        for (var involved : List.of(component, component, actor)) {
            var involvement = CtxFactory.eINSTANCE.createMissionInvolvement();
            involvement.setInvolved(involved);
            mission.getOwnedMissionInvolvements().add(involvement);
        }
        return new Fixture(architecture, mission, capability, component, actor);
    }

    private record Fixture(SystemAnalysis architecture, Mission mission, Capability capability, SystemComponent component, SystemComponent actor) {
    }
}
