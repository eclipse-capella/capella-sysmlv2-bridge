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
package org.eclipse.capella.sysmlv2.bridge.product;

import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.Collection;
import java.util.HashMap;
import java.util.Map;

import org.eclipse.emf.common.util.URI;
import org.eclipse.emf.ecore.EObject;
import org.eclipse.emf.ecore.resource.Resource;
import org.eclipse.emf.ecore.resource.ResourceSet;
import org.eclipse.emf.ecore.xmi.XMLResource;
import org.eclipse.emf.ecore.xmi.impl.XMIResourceImpl;
import org.eclipse.sirius.components.emf.services.JSONResourceFactory;
import org.eclipse.syson.application.configuration.SysONDefaultLibrariesConfiguration;
import org.eclipse.syson.application.configuration.SysONLoadDefaultLibrariesOnApplicationStartConfiguration;
import org.eclipse.syson.sysml.services.SysMLParsingService;

/**
 * Loads expected models (text, on the Arcadia library of the specification) and generated models (XMI, on the library of
 * Capella for SysON). The standard libraries are loaded once for all the tests.
 */
final class SysmlModels {

    private static final String PRODUCT_LIBRARY_ID = "0fbf595a-7e8d-3814-a11b-12ba3223e7f7";

    private static final SysmlModels INSTANCE = new SysmlModels();

    private final ResourceSet resourceSet;

    private final Resource specificationLibrary;

    private final Resource productLibrary;

    private SysmlModels() {
        try {
            this.resourceSet = new SysONDefaultLibrariesConfiguration(new SysONLoadDefaultLibrariesOnApplicationStartConfiguration())
                    .getLibrariesResourceSet();
            var library = Path.of(System.getProperty("bridge.specification.directory"), "lib", "arcadia.sysml");
            this.specificationLibrary = new JSONResourceFactory().createResourceFromPath("arcadia-specification");
            this.specificationLibrary.getContents().add(this.parse(library));
            this.productLibrary = new JSONResourceFactory().createResourceFromPath(PRODUCT_LIBRARY_ID);
            this.resourceSet.getResources().add(this.productLibrary);
            try (InputStream input = SysmlModels.class.getResourceAsStream("/arcadia/library/arcadia.json")) {
                this.productLibrary.load(input, Map.of());
            }
            this.resourceSet.getResources().remove(this.productLibrary);
        } catch (IOException exception) {
            throw new IllegalStateException(exception);
        }
    }

    static synchronized EObject expected(Path sysml) throws IOException {
        return INSTANCE.with(INSTANCE.specificationLibrary, () -> INSTANCE.parse(sysml));
    }

    static synchronized EObject generated(Path xmi) throws IOException {
        return INSTANCE.with(INSTANCE.productLibrary, () -> {
            var resource = new XMIResourceImpl(URI.createFileURI(xmi.toString()));
            INSTANCE.resourceSet.getResources().add(resource);
            // Without this index, EMF goes through the whole model for each reference: 30 minutes on the IFE.
            resource.setIntrinsicIDToEObjectMap(new HashMap<>());
            resource.load(Map.of(XMLResource.OPTION_DEFER_IDREF_RESOLUTION, Boolean.TRUE));
            resource.getAllContents().forEachRemaining(SysmlModels::resolveStoredReferences);
            INSTANCE.resourceSet.getResources().remove(resource);
            return resource.getContents().getFirst();
        });
    }

    /** Resolves the references to the library while it is loaded. EcoreUtil.resolveAll also computes every derived feature. */
    private static void resolveStoredReferences(EObject object) {
        for (var reference : object.eClass().getEAllReferences()) {
            if (!reference.isDerived() && !reference.isContainment() && object.eGet(reference) instanceof Collection<?> values) {
                values.forEach(value -> {
                });
            }
        }
    }

    /** Both libraries are named Arcadia: only one can be in the resource set at a time. */
    private EObject with(Resource library, Loader loader) throws IOException {
        this.resourceSet.getResources().add(library);
        try {
            return loader.load();
        } finally {
            this.resourceSet.getResources().remove(library);
        }
    }

    private EObject parse(Path sysml) throws IOException {
        try (var input = Files.newInputStream(sysml)) {
            var result = new SysMLParsingService().parseDocumentDraft(this.resourceSet, input);
            if (result.root() == null || !result.messages().isEmpty()) {
                throw new IllegalStateException("SysON cannot read " + sysml + ": " + result.messages());
            }
            return result.root();
        }
    }

    private interface Loader {
        EObject load() throws IOException;
    }
}
