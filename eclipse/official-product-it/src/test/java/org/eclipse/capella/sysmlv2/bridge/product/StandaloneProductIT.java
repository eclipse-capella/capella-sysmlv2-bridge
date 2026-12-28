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

import static org.eclipse.capella.sysmlv2.bridge.product.ProductTestSupport.assertTransformation;
import static org.eclipse.capella.sysmlv2.bridge.product.ProductTestSupport.generatedModel;
import static org.eclipse.capella.sysmlv2.bridge.product.ProductTestSupport.transform;
import static org.eclipse.capella.sysmlv2.bridge.product.ProductTestSupport.zipProject;

import java.nio.file.Files;
import java.nio.file.Path;

import org.junit.jupiter.api.Test;

class StandaloneProductIT {

    @Test
    void transformsIfeArchiveHeadlessly() throws Exception {
        var sampleProject = Path.of(System.getProperty("capella.ife.project")).toAbsolutePath();
        var outputRoot = Path.of(System.getProperty("runtime.test.output")).toAbsolutePath().resolve("standalone");
        Files.createDirectories(outputRoot);
        var sampleArchive = outputRoot.resolve("ife.zip");
        var applicationOutput = outputRoot.resolve("application-output");
        zipProject(sampleProject, sampleArchive);

        var execution = transform(sampleArchive, applicationOutput);

        assertTransformation(execution, applicationOutput);
        ReferenceModelComponents.check(sampleProject.resolve("In-Flight Entertainment System.capella"), generatedModel(applicationOutput),
                Path.of("src/test/resources/known-deviations/ife.txt"));
    }
}
