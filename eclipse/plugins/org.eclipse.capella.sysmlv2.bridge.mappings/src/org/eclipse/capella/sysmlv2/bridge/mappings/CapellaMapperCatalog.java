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
package org.eclipse.capella.sysmlv2.bridge.mappings;

import java.util.ArrayList;
import java.util.Comparator;
import java.util.List;
import java.util.Map;

import org.eclipse.capella.model.transverse.services.CommonQueryService;
import org.eclipse.capella.sysmlv2.bridge.mappings.ctx.CapabilityMapper;
import org.eclipse.capella.sysmlv2.bridge.mappings.ctx.MissionMapper;
import org.eclipse.capella.sysmlv2.bridge.mappings.ctx.SystemComponentMapper;
import org.eclipse.capella.sysmlv2.bridge.mappings.ctx.SystemFunctionMapper;
import org.eclipse.capella.sysmlv2.bridge.mappings.fa.ComponentExchangeFunctionalExchangeAllocationMapper;
import org.eclipse.capella.sysmlv2.bridge.mappings.fa.ComponentExchangeMapper;
import org.eclipse.capella.sysmlv2.bridge.mappings.fa.ComponentPortMapper;
import org.eclipse.capella.sysmlv2.bridge.mappings.fa.FunctionInputPortMapper;
import org.eclipse.capella.sysmlv2.bridge.mappings.fa.FunctionOutputPortMapper;
import org.eclipse.capella.sysmlv2.bridge.mappings.fa.FunctionalChainMapper;
import org.eclipse.capella.sysmlv2.bridge.mappings.fa.FunctionalExchangeMapper;
import org.eclipse.capella.sysmlv2.bridge.mappings.information.ExchangeItemMapper;
import org.eclipse.capella.sysmlv2.bridge.mappings.la.CapabilityRealizationMapper;
import org.eclipse.capella.sysmlv2.bridge.mappings.la.LogicalComponentMapper;
import org.eclipse.capella.sysmlv2.bridge.mappings.la.LogicalFunctionMapper;
import org.eclipse.capella.sysmlv2.bridge.mappings.oa.EntityMapper;
import org.eclipse.capella.sysmlv2.bridge.mappings.oa.OperationalActivityMapper;
import org.eclipse.capella.sysmlv2.bridge.mappings.oa.OperationalCapabilityMapper;
import org.eclipse.capella.sysmlv2.bridge.mappings.pa.PhysicalComponentMapper;
import org.eclipse.capella.sysmlv2.bridge.mappings.pa.PhysicalFunctionMapper;
import org.eclipse.emf.ecore.EClass;
import org.eclipse.emf.ecore.EPackage;
import org.obeonetwork.capella.sysmlv2.transformer.mapping.ElementMapper;
import org.obeonetwork.capella.sysmlv2.transformer.reporting.AlignmentStatus;
import org.obeonetwork.capella.sysmlv2.transformer.reporting.FeatureAlignment;
import org.obeonetwork.capella.sysmlv2.transformer.reporting.MetaclassAlignment;
import org.polarsys.capella.common.libraries.LibrariesPackage;
import org.polarsys.capella.core.data.capellacommon.CapellacommonPackage;
import org.polarsys.capella.core.data.capellacore.CapellacorePackage;
import org.polarsys.capella.core.data.capellamodeller.CapellamodellerPackage;
import org.polarsys.capella.core.data.cs.CsPackage;
import org.polarsys.capella.core.data.ctx.CtxPackage;
import org.polarsys.capella.core.data.epbs.EpbsPackage;
import org.polarsys.capella.core.data.fa.FaPackage;
import org.polarsys.capella.core.data.information.InformationPackage;
import org.polarsys.capella.core.data.interaction.InteractionPackage;
import org.polarsys.capella.core.data.la.LaPackage;
import org.polarsys.capella.core.data.oa.OaPackage;
import org.polarsys.capella.core.data.pa.PaPackage;
import org.polarsys.capella.core.data.pa.deployment.DeploymentPackage;
import org.polarsys.capella.core.data.sharedmodel.SharedmodelPackage;

/**
 * Catalog of the Capella element mappers supported by the bridge.
 *
 * @author Raphaël Pagé
 */
public final class CapellaMapperCatalog {
    private static final List<EPackage> CAPELLA_PACKAGES = List.of(CtxPackage.eINSTANCE, FaPackage.eINSTANCE,
            InformationPackage.eINSTANCE, LaPackage.eINSTANCE, OaPackage.eINSTANCE, PaPackage.eINSTANCE);

    private static final Map<String, String> NON_MAPPING_DECISIONS = Map.ofEntries(
            Map.entry("Arcadia::ArcadiaElement",
                    "No standalone mapping for this abstract base; common fields and realizations are mapped by concrete mappers."),
            Map.entry("Arcadia::ArcadiaPackage",
                    "Perspective packages are created by name only; engineeringPerspective metadata is not emitted by the current structure builder."),
            Map.entry("Arcadia::ArcadiaEngineeringPerspective",
                    "No enum-valued perspective annotations are emitted, including Generic and SystemEngineering; retain the existing named package structure."),
            Map.entry("Arcadia::FunctionalChain::involvedFunctions",
                    "Only exchange membership is migrated; function involvements are calculated by the tooling."));

    private static final List<EClass> NOT_TRANSLATED_OAPACKAGE_CLASSES = List.of(OaPackage.Literals.OPERATIONAL_ANALYSIS,
            OaPackage.Literals.ROLE_PKG, OaPackage.Literals.ROLE, OaPackage.Literals.ROLE_ALLOCATION,
            OaPackage.Literals.ROLE_ASSEMBLY_USAGE, OaPackage.Literals.ACTIVITY_ALLOCATION,
            OaPackage.Literals.CONCEPT_PKG, OaPackage.Literals.CONCEPT, OaPackage.Literals.CONCEPT_COMPLIANCE,
            OaPackage.Literals.ITEM_IN_CONCEPT, OaPackage.Literals.CAPABILITY_CONFIGURATION, OaPackage.Literals.LOCATION,
            OaPackage.Literals.ORGANISATIONAL_UNIT, OaPackage.Literals.ORGANISATIONAL_UNIT_COMPOSITION,
            OaPackage.Literals.COMMUNITY_OF_INTEREST, OaPackage.Literals.COMMUNITY_OF_INTEREST_COMPOSITION);

    private static final List<EClass> NOT_TRANSLATED_DEPLOYMENTPACKAGE_CLASSES = List.of(DeploymentPackage.Literals.DEPLOYMENT_ASPECT, DeploymentPackage.Literals.DEPLOYMENT_CONFIGURATION,
            DeploymentPackage.Literals.COMPONENT_INSTANCE, DeploymentPackage.Literals.CONNECTION_INSTANCE,
            DeploymentPackage.Literals.PORT_INSTANCE, DeploymentPackage.Literals.INSTANCE_DEPLOYMENT_LINK,
            DeploymentPackage.Literals.TYPE_DEPLOYMENT_LINK);

    private static final List<EClass> NOT_TRANSLATED_CAPELLACOMMONPACKAGE_CLASSES = List.of(CapellacommonPackage.Literals.TRANSFO_LINK, CapellacommonPackage.Literals.FORK_PSEUDO_STATE,
            CapellacommonPackage.Literals.JOIN_PSEUDO_STATE, CapellacommonPackage.Literals.TERMINATE_PSEUDO_STATE,
            CapellacommonPackage.Literals.ENTRY_POINT_PSEUDO_STATE, CapellacommonPackage.Literals.EXIT_POINT_PSEUDO_STATE);

    private static final List<List<EClass>> NOT_TRANSLATED_CLASSES_BY_PACKAGE = List.of(
            List.of(CapellamodellerPackage.Literals.PROJECT),
            List.of(LibrariesPackage.Literals.MODEL_INFORMATION),
            NOT_TRANSLATED_OAPACKAGE_CLASSES,
            List.of(CtxPackage.Literals.SYSTEM_ANALYSIS, CtxPackage.Literals.OPERATIONAL_ANALYSIS_REALIZATION),
            List.of(LaPackage.Literals.LOGICAL_ARCHITECTURE, LaPackage.Literals.SYSTEM_ANALYSIS_REALIZATION),
            List.of(PaPackage.Literals.PHYSICAL_ARCHITECTURE, PaPackage.Literals.LOGICAL_ARCHITECTURE_REALIZATION),
            NOT_TRANSLATED_DEPLOYMENTPACKAGE_CLASSES,
            List.of(EpbsPackage.Literals.EPBS_ARCHITECTURE, EpbsPackage.Literals.PHYSICAL_ARCHITECTURE_REALIZATION),
            NOT_TRANSLATED_CAPELLACOMMONPACKAGE_CLASSES,
            List.of(CsPackage.Literals.INTERFACE_IMPLEMENTATION, CsPackage.Literals.INTERFACE_USE),
            List.of(InteractionPackage.Literals.ABSTRACT_CAPABILITY_EXTEND, InteractionPackage.Literals.ABSTRACT_CAPABILITY_EXTENSION_POINT),
            List.of(SharedmodelPackage.Literals.GENERIC_PKG));

    private CapellaMapperCatalog() {
        /* This utility class should not be instantiated */
    }

    /**
     * Creates all mappers supported by the bridge.
     *
     * @return the supported element mappers
     */
    @Rule({ "PKG-12", "REAL-05" })
    public static List<ElementMapper<?, ?>> createMappers() {
        return List.of(new LogicalComponentMapper(), new EntityMapper(), new SystemComponentMapper(),
                new PhysicalComponentMapper(), new OperationalActivityMapper(), new SystemFunctionMapper(),
                new LogicalFunctionMapper(), new PhysicalFunctionMapper(), new FunctionInputPortMapper(),
                new FunctionOutputPortMapper(), new ComponentPortMapper(), new FunctionalExchangeMapper(),
                new ExchangeItemMapper(), new ComponentExchangeMapper(), new ComponentExchangeFunctionalExchangeAllocationMapper(), new CapabilityMapper(), new OperationalCapabilityMapper(),
                new CapabilityRealizationMapper(), new FunctionalChainMapper(), new MissionMapper());
    }

    /**
     * Returns explicit decisions not to emit standalone concepts or feature semantics. Keys identify definitions or
     * members declared in lib/arcadia.sysml. Values explain the omitted information and why it is not migrated.
     *
     * @return immutable non-mapping decisions, independent of mapper coverage metrics
     */
    public static Map<String, String> getNonMappingDecisions() {
        return NON_MAPPING_DECISIONS;
    }

    /**
     * Returns the alignment catalog for assessed Capella concepts.
     *
     * @return the alignment catalog
     */
    public static List<MetaclassAlignment> getAlignmentCatalog() {
        var result = new ArrayList<MetaclassAlignment>();
        createMappers().stream().map(CapellaMapperCatalog::alignment).forEach(result::add);
        NOT_TRANSLATED_CLASSES_BY_PACKAGE.stream().flatMap(List::stream).forEach(sourceType -> result.add(unsupported(sourceType)));
        result.add(unsupportedWhenOwnedBy(CapellacorePackage.Literals.KEY_VALUE, CapellacommonPackage.Literals.TRANSFO_LINK));
        return List.copyOf(result);
    }

    private static MetaclassAlignment alignment(ElementMapper<?, ?> mapper) {
        var features = mapper.getFeatureMappings().stream()
                .sorted(Comparator.comparing(feature -> feature.getCapellaFeature().getName()))
                .map(feature -> {
                    AlignmentStatus alignment;
                    if (feature.getSysmlFeature().startsWith(CommonQueryService.ARCADIA_PREFIX)) {
                        alignment = AlignmentStatus.CONFIRMED;
                    } else {
                        alignment = AlignmentStatus.SYSML_STANDARD;
                    }
                    return new FeatureAlignment(feature.getCapellaFeature().getName(), feature.getSysmlFeature(), alignment);
                })
                .toList();
        return new MetaclassAlignment(findCorrespondingEClass(mapper.getSourceClass()), mapper.getTargetQualifiedName(), AlignmentStatus.CONFIRMED, features);
    }

    private static EClass findCorrespondingEClass(Class<?> sourceClass) {
        return CAPELLA_PACKAGES.stream()
                .flatMap(ePackage -> ePackage.getEClassifiers().stream())
                .filter(EClass.class::isInstance)
                .map(EClass.class::cast)
                .filter(eClass -> sourceClass.equals(eClass.getInstanceClass()))
                .findFirst()
                .orElseThrow(() -> new IllegalArgumentException("Mapper source class is absent from the Capella metamodel: " + sourceClass.getName()));
    }

    private static MetaclassAlignment unsupported(EClass sourceType) {
        return new MetaclassAlignment(sourceType, null, AlignmentStatus.NO_EQUIVALENT, List.of());
    }

    private static MetaclassAlignment unsupportedWhenOwnedBy(EClass sourceType, EClass directOwnerType) {
        return new MetaclassAlignment(sourceType, null, AlignmentStatus.NO_EQUIVALENT, List.of(), directOwnerType);
    }

}
