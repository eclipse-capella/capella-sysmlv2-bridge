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

import static org.eclipse.capella.model.transverse.services.CommonQueryService.ARCADIA_PREFIX;
import static org.eclipse.capella.model.transverse.services.CommonQueryService.ARCADIA_REALIZATION;
import static org.eclipse.capella.model.transverse.services.CommonQueryService.ARCADIA_REALIZED;
import static org.eclipse.capella.model.transverse.services.CommonQueryService.ARCADIA_REALIZING;
import static org.eclipse.capella.model.transverse.services.CommonQueryService.PATH_SEPARATOR;

import java.util.List;
import java.util.Set;
import java.util.stream.Stream;

import org.eclipse.capella.model.transverse.services.CommonQueryService;
import org.eclipse.capella.model.transverse.services.CommonUpdateService;
import org.eclipse.syson.sysml.Element;
import org.eclipse.syson.sysml.Feature;
import org.eclipse.syson.sysml.Usage;
import org.obeonetwork.capella.sysmlv2.transformer.mapping.DocumentingMapping;
import org.obeonetwork.capella.sysmlv2.transformer.mapping.FeatureMapping;
import org.obeonetwork.capella.sysmlv2.transformer.transformation.EObjectUtils;
import org.obeonetwork.capella.sysmlv2.transformer.transformation.TransformationContext;
import org.polarsys.capella.common.data.modellingcore.ModellingcorePackage;
import org.polarsys.capella.core.data.capellacore.CapellaElement;
import org.polarsys.capella.core.data.capellacore.CapellacorePackage;
import org.polarsys.capella.core.data.capellacore.NamedElement;
import org.polarsys.capella.core.data.cs.Component;
import org.polarsys.capella.core.data.cs.CsPackage;
import org.polarsys.capella.core.data.fa.AbstractFunction;
import org.polarsys.capella.core.data.fa.FaPackage;
import org.polarsys.capella.core.data.information.InformationPackage;
import org.polarsys.capella.core.data.information.Port;

/**
 * Factory methods for the {@link FeatureMapping} declarations shared by the different Capella element mappers.
 * 
 * @author Raphaël Pagé
 */
public final class FeatureMappingCatalog {

    private static final CommonUpdateService COMMON_UPDATE_SERVICE = new CommonUpdateService();

    /**
     * Features commonly ignored when mapping Arcadia elements.
     */
    public static final Set<String> ARCADIA_ELEMENT_IGNORED_FEATURES = Set.of(
            CapellacorePackage.Literals.CAPELLA_ELEMENT__SUMMARY.getName(),
            ModellingcorePackage.Literals.PUBLISHABLE_ELEMENT__VISIBLE_IN_DOC.getName(),
            ModellingcorePackage.Literals.PUBLISHABLE_ELEMENT__VISIBLE_IN_LM.getName(),
            CapellacorePackage.Literals.CAPELLA_ELEMENT__REVIEW.getName(),
            ModellingcorePackage.Literals.MODEL_ELEMENT__SID.getName());

    @Rule({ "COMP-06", "COMP-07" })
    public static final Set<String> GENERALIZABLE_ELEMENT_IGNORE_FEATURE = Set.of(
            CapellacorePackage.Literals.GENERALIZABLE_ELEMENT__ABSTRACT.getName(),
            CapellacorePackage.Literals.GENERALIZABLE_ELEMENT__SUPER.getName(),
            CapellacorePackage.Literals.GENERALIZABLE_ELEMENT__SUB.getName());

    private FeatureMappingCatalog() {
        /* This utility class should not be instantiated */
    }

    /**
     * Creates the features commonly mapped for Arcadia elements.
     *
     * @param <S>
     *            the mapped Capella element type
     * @return the feature mappings
     */
    @Rule({ "ELEM-02", "MIG-1" })
    public static <S extends NamedElement> List<FeatureMapping<S>> getArcadiaElementMappings() {
        var name = new FeatureMapping<S>(ModellingcorePackage.Literals.ABSTRACT_NAMED_ELEMENT__NAME, SysmlNames.DECLARED_NAME,
                (source, context) -> MapperUtils.require(context.traceability(), source, Element.class).setDeclaredName(source.getName()));
        return Stream.concat(Stream.of(name), FeatureMappingCatalog.<S> getArcadiaElementMetadataMappings().stream()).toList();
    }

    /**
     * Creates metadata mappings shared by named elements and unnamed relationships.
     *
     * @param <S>
     *            the mapped Capella element type
     * @return the metadata mappings
     */
    public static <S extends CapellaElement> List<FeatureMapping<S>> getArcadiaElementMetadataMappings() {
        return List.of(
                new FeatureMapping<>(CapellacorePackage.Literals.CAPELLA_ELEMENT__DESCRIPTION, SysmlNames.DESCRIPTION,
                        (source, context) -> COMMON_UPDATE_SERVICE.setElementDescription(MapperUtils.require(context.traceability(), source, Element.class), source.getDescription())),
                new FeatureMapping<>(CapellacorePackage.Literals.CAPELLA_ELEMENT__STATUS, ArcadiaNames.STATUS, FeatureMappingCatalog::mapStatus),
                new FeatureMapping<>(ModellingcorePackage.Literals.MODEL_ELEMENT__ID, SysmlNames.ALIAS_ID,
                        (source, context) -> MapperUtils.require(context.traceability(), source, Element.class).getAliasIds().add(source.getId())));
    }

    private static void mapStatus(CapellaElement source, TransformationContext context) {
        if (source.getStatus() == null) {
            return;
        }
        var status = switch (source.getStatus().getName()) {
            case "DRAFT" -> "tbd";
            case "TO BE REVIEWED" -> "tbr";
            case "TO BE DISCUSSED" -> "tbc";
            case "REWORK NECESSARY", "UNDER REWORK" -> "open";
            case "REVIEWED" -> "done";
            case null, default -> null;
        };
        if (status == null) {
            context.diagnostics().addWarning(source, "Unable to map custom progress status: " + EObjectUtils.describe(source.getStatus()));
        } else {
            COMMON_UPDATE_SERVICE.setStatusKind(MapperUtils.require(context.traceability(), source, Feature.class), status);
        }
    }

    /**
     * Creates the realization features mapped for Arcadia functions.
     *
     * @param <S>
     *            the mapped Capella function type
     * @return the feature mappings
     */
    public static <S extends AbstractFunction> List<FeatureMapping<S>> getFunctionMappings() {
        return List.of(
                new FeatureMapping<>(FaPackage.Literals.ABSTRACT_FUNCTION__OWNED_FUNCTION_REALIZATIONS,
                        ARCADIA_PREFIX + ARCADIA_REALIZATION + PATH_SEPARATOR + ARCADIA_REALIZED, ARCADIA_PREFIX + ARCADIA_REALIZATION,
                        (S source, TransformationContext context) -> MapperUtils.mapRealizationLinks(source.getOwnedFunctionRealizations(),
                                context.traceability())),
                new DocumentingMapping<>(FaPackage.Literals.ABSTRACT_FUNCTION__OUT_FUNCTION_REALIZATIONS, ARCADIA_PREFIX + ARCADIA_REALIZATION + PATH_SEPARATOR + ARCADIA_REALIZED),
                new DocumentingMapping<>(FaPackage.Literals.ABSTRACT_FUNCTION__IN_FUNCTION_REALIZATIONS, ARCADIA_PREFIX + ARCADIA_REALIZATION + PATH_SEPARATOR + ARCADIA_REALIZING));
    }

    /**
     * Creates the realization features mapped for Arcadia port.
     *
     * @param <S>
     *            the mapped Capella function type
     * @return the feature mappings
     */
    public static <S extends Port> List<FeatureMapping<S>> getPortRealizationMappings() {
        return List.of(
                new FeatureMapping<>(InformationPackage.Literals.PORT__OWNED_PORT_REALIZATIONS,
                        ARCADIA_PREFIX + ARCADIA_REALIZATION + PATH_SEPARATOR + ARCADIA_REALIZED, ARCADIA_PREFIX + ARCADIA_REALIZATION,
                        (S source, TransformationContext context) -> MapperUtils.mapRealizationLinks(source.getOwnedPortRealizations(),
                                context.traceability())),
                new DocumentingMapping<>(InformationPackage.Literals.PORT__OUTGOING_PORT_REALIZATIONS, ARCADIA_PREFIX + ARCADIA_REALIZATION + PATH_SEPARATOR + ARCADIA_REALIZED),
                new DocumentingMapping<>(InformationPackage.Literals.PORT__INCOMING_PORT_REALIZATIONS, ARCADIA_PREFIX + ARCADIA_REALIZATION + PATH_SEPARATOR + ARCADIA_REALIZING));
    }

    /**
     * Creates the features commonly mapped for Arcadia components.
     *
     * @param <S>
     *            the mapped Capella component type
     * @param <T>
     *            the mapped SysML usage type
     * @return the feature mappings
     */
    @Rule({ "COMP-02", "COMP-03" })
    public static <S extends Component> List<FeatureMapping<S>> getComponentMappings() {
        return List.of(
                new FeatureMapping<>(FaPackage.Literals.ABSTRACT_FUNCTIONAL_BLOCK__OWNED_FUNCTIONAL_ALLOCATION, ArcadiaNames.COMPONENT_ALLOCATED_FUNCTIONS,
                        (source, context) -> MapperUtils.addFunctionAllocation(source, MapperUtils.require(context.traceability(), source, Usage.class), context.traceability())),
                new FeatureMapping<>(CsPackage.Literals.COMPONENT__OWNED_COMPONENT_REALIZATIONS,
                        ARCADIA_PREFIX + ARCADIA_REALIZATION + PATH_SEPARATOR + ARCADIA_REALIZED, ARCADIA_PREFIX + ARCADIA_REALIZATION,
                        (source, context) -> MapperUtils.mapRealizationLinks(source.getOwnedComponentRealizations(), context.traceability())),
                new DocumentingMapping<>(CsPackage.Literals.COMPONENT__REALIZED_COMPONENTS, ARCADIA_PREFIX + ARCADIA_REALIZATION + PATH_SEPARATOR + ARCADIA_REALIZED),
                new DocumentingMapping<>(CsPackage.Literals.COMPONENT__REALIZING_COMPONENTS, ARCADIA_PREFIX + ARCADIA_REALIZATION + PATH_SEPARATOR + ARCADIA_REALIZING),
                new FeatureMapping<>(CsPackage.Literals.COMPONENT__ACTOR, ArcadiaNames.COMPONENT_IS_ACTOR,
                        (source, context) -> COMMON_UPDATE_SERVICE.setBooleanAttribute(MapperUtils.require(context.traceability(), source, Usage.class), ArcadiaNames.COMPONENT,
                                CommonQueryService.ARCADIA_IS_ACTOR,
                                source.isActor())),
                new FeatureMapping<>(CsPackage.Literals.COMPONENT__HUMAN, ArcadiaNames.COMPONENT_IS_HUMAN,
                        (source, context) -> COMMON_UPDATE_SERVICE.setBooleanAttribute(MapperUtils.require(context.traceability(), source, Usage.class), ArcadiaNames.COMPONENT,
                                CommonQueryService.ARCADIA_IS_HUMAN,
                                source.isHuman())));
    }

}
