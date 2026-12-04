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
package org.obeonetwork.capella.sysmlv2.transformer.reporting;

import java.util.List;
import java.util.Objects;
import java.util.Set;
import java.util.stream.Collectors;

import org.eclipse.emf.ecore.EClass;
import org.eclipse.emf.ecore.EObject;

/**
 * Immutable report containing all transformation coverage dimensions.
 *
 * @author Raphaël Pagé
 */
public record TransformationCoverageReport(List<MetaclassCoverage> metaclassCoverages,
        List<ArcadiaElementCoverage> arcadiaConcepts, List<MetaclassAlignment> alignments) {

    public TransformationCoverageReport {
        metaclassCoverages = List.copyOf(Objects.requireNonNull(metaclassCoverages, "metaclassCoverages must not be null"));
        arcadiaConcepts = List.copyOf(arcadiaConcepts);
        alignments = List.copyOf(Objects.requireNonNull(alignments, "alignments must not be null"));
    }

    public Set<EClass> implementedTypes() {
        return this.metaclassCoverages.stream()
                .filter(MetaclassCoverage::implemented)
                .map(MetaclassCoverage::metaclass)
                .collect(Collectors.toUnmodifiableSet());
    }

    /**
     * Returns whether a source class is explicitly declared unsupported.
     */
    public boolean isUnsupported(EClass sourceType) {
        return this.alignments.stream().anyMatch(alignment -> alignment.sourceType() == sourceType
                && alignment.status() == AlignmentStatus.NO_EQUIVALENT && alignment.directOwnerType() == null);
    }

    /**
     * Returns whether an unsupported declaration applies to this source and its direct owner.
     */
    public boolean isUnsupported(EObject source) {
        return this.alignments.stream().anyMatch(alignment -> alignment.sourceType() == source.eClass()
                && alignment.status() == AlignmentStatus.NO_EQUIVALENT
                && (alignment.directOwnerType() == null || alignment.directOwnerType().isInstance(source.eContainer())));
    }

    /** Returns the concrete Arcadia concepts declared as element mapper targets or created by feature mappings. */
    public Set<String> declaredLibraryClasses() {
        return this.arcadiaConcepts.stream()
                .filter(ArcadiaElementCoverage::used)
                .filter(coverage -> coverage.element().concreteDefinition())
                .map(coverage -> coverage.element().qualifiedName())
                .collect(Collectors.toUnmodifiableSet());
    }
}
