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

import static org.junit.jupiter.api.Assertions.assertEquals;

import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.List;

import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.ValueSource;

/**
 * Compares the components generated for the cases of the migration corpus with the expected ones.
 *
 * The differences must be exactly the ones listed in known-deviations, each with the rule that explains it.
 */
class ComponentCorpusIT {

    @ParameterizedTest
    @ValueSource(strings = { "05-component-canonical", "05-component" })
    void generatesTheExpectedComponents(String name) throws Exception {
        var corpusCase = Path.of(System.getProperty("bridge.corpus.directory"), name);
        var output = Path.of(System.getProperty("runtime.test.output")).toAbsolutePath().resolve(name);
        Files.createDirectories(output);

        var execution = ProductTestSupport.transform(corpusCase.resolve("input/" + name + ".zip"), output);
        assertEquals(0, execution.exitCode(), execution.output());

        var expected = ComponentFacts.of(SysmlModels.expected(corpusCase.resolve("expected/" + name + ".sysml")));
        var actual = ComponentFacts.of(SysmlModels.generated(ProductTestSupport.generatedModel(output)));
        var deviations = new ArrayList<String>();
        minus(expected, actual).forEach(fact -> deviations.add("missing " + fact));
        minus(actual, expected).forEach(fact -> deviations.add("unexpected " + fact));
        Files.write(output.resolve("deviations.txt"), deviations);

        var known = Files.readAllLines(Path.of("src/test/resources/known-deviations", name + ".txt")).stream()
                .filter(line -> !line.isBlank() && !line.startsWith("#"))
                .map(line -> line.substring(line.indexOf(' ') + 1))
                .toList();
        assertEquals(String.join("\n", known.stream().sorted().toList()), String.join("\n", deviations.stream().sorted().toList()),
                "New deviation, or known deviation that no longer exists; see " + output.resolve("deviations.txt"));
    }

    private static List<String> minus(List<String> left, List<String> right) {
        var result = new ArrayList<>(left);
        right.forEach(result::remove);
        return result;
    }
}
