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

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.List;

import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.MethodSource;

/**
 * Transforms every case of the migration corpus with the packaged product.
 *
 * The cases that have a file in known-deviations are also compared with their expected model: the differences must be
 * exactly the listed ones, each with the rule that explains it. Only components are compared for now.
 */
class CorpusIT {

    private static final Path CORPUS = Path.of(System.getProperty("bridge.corpus.directory"));

    static List<String> cases() throws IOException {
        try (var directories = Files.list(CORPUS)) {
            return directories.filter(Files::isDirectory).map(directory -> directory.getFileName().toString()).sorted().toList();
        }
    }

    @ParameterizedTest
    @MethodSource("cases")
    void transformsTheCase(String name) throws Exception {
        var output = Path.of(System.getProperty("runtime.test.output")).toAbsolutePath().resolve(name);
        Files.createDirectories(output);

        var execution = ProductTestSupport.transform(CORPUS.resolve(name + "/input/" + name + ".zip"), output);
        assertEquals(0, execution.exitCode(), execution.output());
        var generated = ProductTestSupport.generatedModel(output);

        var knownDeviations = Path.of("src/test/resources/known-deviations", name + ".txt");
        if (Files.exists(knownDeviations)) {
            compareComponents(name, generated, knownDeviations, output.resolve("deviations.txt"));
        }
    }

    private static void compareComponents(String name, Path generated, Path knownDeviations, Path report) throws IOException {
        var expected = ComponentFacts.of(SysmlModels.expected(CORPUS.resolve(name + "/expected/" + name + ".sysml")));
        var actual = ComponentFacts.of(SysmlModels.generated(generated));
        var deviations = new ArrayList<String>();
        minus(expected, actual).forEach(fact -> deviations.add("missing " + fact));
        minus(actual, expected).forEach(fact -> deviations.add("unexpected " + fact));
        Files.write(report, deviations);

        var known = Files.readAllLines(knownDeviations).stream()
                .filter(line -> !line.isBlank() && !line.startsWith("#"))
                .map(line -> line.substring(line.indexOf(' ') + 1))
                .toList();
        assertEquals(String.join("\n", known.stream().sorted().toList()), String.join("\n", deviations.stream().sorted().toList()),
                "New deviation, or known deviation that no longer exists; see " + report);
    }

    private static List<String> minus(List<String> left, List<String> right) {
        var result = new ArrayList<>(left);
        right.forEach(result::remove);
        return result;
    }
}
