/*******************************************************************************
 * Copyright (c) 2026 Obeo.
 * This program and the accompanying materials
 * are made available under the terms of the Eclipse Public License v2.0
 * which accompanies this distribution, and is available at
 * https://www.eclipse.org/legal/epl-2.0/
 *
 * SPDX-License-Identifier: EPL-2.0
 *******************************************************************************/
package org.obeonetwork.capella.sysmlv2.transformer;

import static org.assertj.core.api.Assertions.assertThat;

import java.util.concurrent.atomic.AtomicBoolean;

import org.eclipse.emf.ecore.EObject;
import org.junit.jupiter.api.Test;
import org.obeonetwork.capella.sysmlv2.transformer.mapping.FeatureMapping;

class FeatureMappingTest {

    @Test
    void mappingRunsWithSourceAndContext() {
        var source = TestEObjects.logicalComponent("Source");
        var target = TestEObjects.create("http://example.org/sysml", "Element");
        var transformed = new AtomicBoolean();
        var context = TestContexts.create();
        var mapping = new FeatureMapping<EObject>(source.eClass().getEStructuralFeature("name"), "target",
                (mappedSource, mappedContext) -> transformed.set(mappedSource == source && mappedContext == context
                        && target != null));

        mapping.transform(source, context);

        assertThat(transformed).isTrue();
        assertThat(mapping.getCreatedConcept()).isEmpty();
    }

    @Test
    void mappingIsNotDeferred() {
        var source = TestEObjects.logicalComponent("Source");
        var context = TestContexts.create();
        var transformed = new AtomicBoolean();
        var mapping = new FeatureMapping<EObject>(source.eClass().getEStructuralFeature("name"), "target", "Arcadia::Realization",
                (mappedSource, mappedContext) -> transformed.set(mappedSource == source && mappedContext == context));

        mapping.transform(source, context);

        assertThat(transformed).isTrue();
        assertThat(mapping.getCreatedConcept()).contains("Arcadia::Realization");
    }
}
