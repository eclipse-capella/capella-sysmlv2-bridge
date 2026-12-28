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
package org.eclipse.capella.sysmlv2.bridge.mappings.fa;

import java.util.List;
import java.util.Set;
import java.util.stream.Stream;

import org.eclipse.capella.model.transverse.services.CommonCreationService;
import org.eclipse.capella.sysmlv2.bridge.mappings.ArcadiaNames;
import org.eclipse.capella.sysmlv2.bridge.mappings.FeatureMappingCatalog;
import org.eclipse.capella.sysmlv2.bridge.mappings.MapperUtils;
import org.eclipse.emf.ecore.EObject;
import org.eclipse.syson.sysml.AllocationUsage;
import org.eclipse.syson.sysml.FlowUsage;
import org.eclipse.syson.sysml.InterfaceUsage;
import org.obeonetwork.capella.sysmlv2.transformer.mapping.DocumentingMapping;
import org.obeonetwork.capella.sysmlv2.transformer.mapping.ElementMapper;
import org.obeonetwork.capella.sysmlv2.transformer.mapping.FeatureMapping;
import org.obeonetwork.capella.sysmlv2.transformer.transformation.TransformationContext;
import org.polarsys.capella.common.data.modellingcore.ModellingcorePackage;
import org.polarsys.capella.core.data.fa.ComponentExchange;
import org.polarsys.capella.core.data.fa.ComponentExchangeFunctionalExchangeAllocation;
import org.polarsys.capella.core.data.fa.FaPackage;
import org.polarsys.capella.core.data.fa.FunctionalExchange;

/**
 * Maps Capella exchange allocations using service-owned creation.
 *
 * @author Raphaël Pagé
 */
public final class ComponentExchangeFunctionalExchangeAllocationMapper
        extends ElementMapper<ComponentExchangeFunctionalExchangeAllocation, AllocationUsage> {
    private static final CommonCreationService CREATION_SERVICE = new CommonCreationService();

    public ComponentExchangeFunctionalExchangeAllocationMapper() {
        super(ComponentExchangeFunctionalExchangeAllocation.class, ArcadiaNames.EXCHANGE_ALLOCATION);
    }

    @Override
    public List<EObject> getCreationDependencies(ComponentExchangeFunctionalExchangeAllocation source) {
        var allocating = source.getSourceElement();
        var allocated = source.getTargetElement();
        if (!(allocating instanceof ComponentExchange) || !(allocated instanceof FunctionalExchange)
                || allocating.eIsProxy() || allocated.eIsProxy()) {
            throw new IllegalArgumentException("Missing or unsupported exchange allocation endpoint");
        }
        if (source.eContainer() != allocating) {
            throw new IllegalArgumentException("Exchange allocation must be owned by its allocating component exchange");
        }
        return List.of(allocating, allocated);
    }

    @Override
    protected AllocationUsage createTarget(ComponentExchangeFunctionalExchangeAllocation source, TransformationContext context) {
        var endpoints = getCreationDependencies(source);
        var componentExchange = MapperUtils.require(context.traceability(), endpoints.getFirst(), InterfaceUsage.class);
        var functionalExchange = MapperUtils.require(context.traceability(), endpoints.getLast(), FlowUsage.class);
        var target = CREATION_SERVICE.createExchangeAllocation(functionalExchange, componentExchange);
        // The service can return an existing allocation; preserve the first source's metadata.
        if (target != null && context.traceability().containsTarget(target)) {
            throw new IllegalStateException("Exchange allocation target is already registered for another source");
        }
        return target;
    }

    @Override
    public List<FeatureMapping<ComponentExchangeFunctionalExchangeAllocation>> getFeatureMappings() {
        List<FeatureMapping<ComponentExchangeFunctionalExchangeAllocation>> endpoints = List.of(
                new DocumentingMapping<>(ModellingcorePackage.Literals.ABSTRACT_TRACE__SOURCE_ELEMENT,
                        ArcadiaNames.EXCHANGE_ALLOCATION_COMPONENT_EXCHANGE),
                new DocumentingMapping<>(ModellingcorePackage.Literals.ABSTRACT_TRACE__TARGET_ELEMENT,
                        ArcadiaNames.EXCHANGE_ALLOCATION_FUNCTIONAL_EXCHANGE),
                new DocumentingMapping<>(FaPackage.Literals.COMPONENT_EXCHANGE_FUNCTIONAL_EXCHANGE_ALLOCATION__ALLOCATING_COMPONENT_EXCHANGE,
                        ArcadiaNames.EXCHANGE_ALLOCATION_COMPONENT_EXCHANGE),
                new DocumentingMapping<>(FaPackage.Literals.COMPONENT_EXCHANGE_FUNCTIONAL_EXCHANGE_ALLOCATION__ALLOCATED_FUNCTIONAL_EXCHANGE,
                        ArcadiaNames.EXCHANGE_ALLOCATION_FUNCTIONAL_EXCHANGE));
        List<FeatureMapping<ComponentExchangeFunctionalExchangeAllocation>> metadata = FeatureMappingCatalog.getArcadiaElementMetadataMappings();
        return Stream.concat(metadata.stream(), endpoints.stream()).toList();
    }

    @Override
    public Set<String> getIgnoredFeatures() {
        return FeatureMappingCatalog.ARCADIA_ELEMENT_IGNORED_FEATURES;
    }
}
