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
package org.eclipse.capella.sysmlv2.bridge.mappings.ctx;

import java.util.ArrayList;
import java.util.Collection;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Optional;
import java.util.Set;
import java.util.function.Function;

import org.eclipse.capella.model.transverse.services.CommonCreationService;
import org.eclipse.capella.model.transverse.services.CommonQueryService;
import org.eclipse.capella.model.transverse.services.CommonUpdateService;
import org.eclipse.capella.sysmlv2.bridge.mappings.ArcadiaNames;
import org.eclipse.capella.sysmlv2.bridge.mappings.FeatureMappingCatalog;
import org.eclipse.capella.sysmlv2.bridge.mappings.MapperUtils;
import org.eclipse.emf.ecore.EClass;
import org.eclipse.emf.ecore.EObject;
import org.eclipse.syson.sysml.Feature;
import org.eclipse.syson.sysml.OccurrenceUsage;
import org.eclipse.syson.sysml.SysmlPackage;
import org.obeonetwork.capella.sysmlv2.transformer.mapping.ElementMapper;
import org.obeonetwork.capella.sysmlv2.transformer.mapping.FeatureMapping;
import org.obeonetwork.capella.sysmlv2.transformer.transformation.EObjectUtils;
import org.obeonetwork.capella.sysmlv2.transformer.transformation.TransformationContext;
import org.polarsys.capella.core.data.cs.BlockArchitecture;
import org.polarsys.capella.core.data.ctx.CapabilityExploitation;
import org.polarsys.capella.core.data.ctx.CtxPackage;
import org.polarsys.capella.core.data.ctx.Mission;
import org.polarsys.capella.core.data.ctx.MissionInvolvement;
import org.polarsys.capella.core.data.ctx.SystemAnalysis;

/**
 * Maps System Analysis missions to Arcadia mission occurrences.
 */
public final class MissionMapper extends ElementMapper<Mission, OccurrenceUsage> {
    private static final CommonCreationService CREATION_SERVICE = new CommonCreationService();

    private static final CommonUpdateService UPDATE_SERVICE = new CommonUpdateService();

    public MissionMapper() {
        super(Mission.class, ArcadiaNames.MISSION);
    }

    @Override
    protected OccurrenceUsage createTarget(Mission source, TransformationContext context) {
        var parent = source.eContainer();
        while (parent != null && !(parent instanceof BlockArchitecture)) {
            parent = parent.eContainer();
        }
        if (!(parent instanceof SystemAnalysis)) {
            throw new IllegalStateException("Unable to find a System Analysis owning architecture for mission");
        }
        return CREATION_SERVICE.createMission(context.modelStructure().systemAnalysis().capabilitiesPackage());
    }

    @Override
    public List<FeatureMapping<Mission>> getFeatureMappings() {
        var mappings = new ArrayList<FeatureMapping<Mission>>(FeatureMappingCatalog.getArcadiaElementMappings());
        mappings.add(FeatureMapping.forReferencedElements(CtxPackage.Literals.MISSION__OWNED_CAPABILITY_EXPLOITATIONS,
                ArcadiaNames.MISSION_EXPLOITED_CAPABILITIES,
                (source, context) -> mapReferences(source, source.getOwnedCapabilityExploitations(), CapabilityExploitation::getCapability,
                        CommonQueryService.ARCADIA_EXPLOITED_CAPABILITIES, SysmlPackage.eINSTANCE.getOccurrenceUsage(), context)));
        mappings.add(FeatureMapping.forReferencedElements(CtxPackage.Literals.MISSION__OWNED_MISSION_INVOLVEMENTS,
                ArcadiaNames.MISSION_INVOLVED_COMPONENTS,
                (source, context) -> mapReferences(source, source.getOwnedMissionInvolvements(), MissionInvolvement::getInvolved,
                        CommonQueryService.ARCADIA_INVOLVED_COMPONENTS, SysmlPackage.eINSTANCE.getPartUsage(), context)));
        return mappings;
    }

    private static <L extends EObject> void mapReferences(Mission source, Collection<L> links, Function<L, ? extends EObject> referencedElement,
            String name, EClass type, TransformationContext context) {
        var traceability = context.traceability();
        var mappedLinks = new LinkedHashMap<L, Feature>();
        for (var link : links) {
            var value = referencedElement.apply(link);
            var target = Optional.ofNullable(value).flatMap(traceability::lookupTarget).filter(type::isInstance);
            if (target.isPresent()) {
                mappedLinks.put(link, (Feature) target.get());
            } else {
                traceability.unregister(link);
                context.diagnostics().addError(source, "Unable to map " + name + " reference: "
                        + (value == null ? "missing referenced element" : EObjectUtils.describe(value)));
            }
        }
        UPDATE_SERVICE.setFeatureReferenceValues(MapperUtils.require(traceability, source, OccurrenceUsage.class),
                ArcadiaNames.MISSION, name, mappedLinks.values().stream().distinct().toList(), type);
        mappedLinks.keySet().forEach(traceability::markMapped);
    }

    @Override
    public Set<String> getIgnoredFeatures() {
        return FeatureMappingCatalog.ARCADIA_ELEMENT_IGNORED_FEATURES;
    }
}
