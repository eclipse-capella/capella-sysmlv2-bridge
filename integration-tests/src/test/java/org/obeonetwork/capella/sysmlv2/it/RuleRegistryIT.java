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
package org.obeonetwork.capella.sysmlv2.it;

import static org.assertj.core.api.Assertions.assertThat;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.Comparator;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.TreeMap;
import java.util.TreeSet;
import java.util.regex.Pattern;
import java.util.stream.Collectors;

import org.junit.jupiter.api.Test;

/** Checks that doc/rules.md lists every rule, and that its statuses and links match the code. */
class RuleRegistryIT {

    private static final Path DOC = Path.of("../doc");

    private static final Path MAPPING = Path.of("src/test/resources/spec/arcadia-library-1.0.0/doc/mapping");

    private static final Path DEVIATIONS = Path.of("../eclipse/official-product-it/src/test/resources/known-deviations");

    private static final String RULE = "[A-Z]+-\\d+";

    private final Map<String, Entry> registry = readRegistry();

    private final Map<String, String> implementations = links(Path.of("../eclipse/plugins"));

    private final Map<String, String> tests = links(Path.of("../eclipse/tests"));

    @Test
    void everyRuleIsRegistered() throws IOException {
        var rules = new TreeSet<String>();
        rules.addAll(find(MAPPING.resolve("05-Component.md"), "(?m)^\\| <a id=\"[^\"]+\"></a>(COMP-\\d+)"));
        rules.addAll(find(MAPPING.resolve("06-NodeAndBehaviorComponents.md"), "(?m)^\\| <a id=\"[^\"]+\"></a>(NODE-\\d+)"));
        assertThat(rules).hasSizeGreaterThanOrEqualTo(13);
        rules.addAll(find(DOC.resolve("migration-rules.md"), "(MIG-\\d+)"));
        // Reserved and unused.
        rules.remove("MIG-86");

        assertThat(this.registry.keySet()).containsAll(rules);
    }

    @Test
    void linksMatchTheAnnotations() {
        assertThat(this.registry.keySet()).containsAll(this.implementations.keySet()).containsAll(this.tests.keySet());
        this.registry.forEach((rule, entry) -> {
            assertThat(entry.implementation()).as("Implementation of " + rule).isEqualTo(this.implementations.getOrDefault(rule, "-"));
            assertThat(entry.test()).as("Test of " + rule).isEqualTo(this.tests.getOrDefault(rule, "-"));
        });
    }

    @Test
    void statusesMatchTheCode() throws IOException {
        var gaps = new TreeSet<String>();
        for (var file : javaFiles(Path.of("../eclipse/tests"))) {
            gaps.addAll(find(file, "KnownGap\\.of\\(\"(" + RULE + ")\""));
        }
        assertThat(withStatus("gap")).isEqualTo(gaps);
        assertThat(withStatus("covered", "gap")).isEqualTo(new TreeSet<>(this.tests.keySet()));
        assertThat(this.implementations.keySet()).containsAll(withStatus("covered"));
    }

    @Test
    void knownDeviationsOnlyConcernGaps() throws IOException {
        var allowed = withStatus("gap");
        // The rules on function packages are not registered yet.
        allowed.add("PKG-01");
        try (var files = Files.list(DEVIATIONS)) {
            for (var file : files.toList()) {
                assertThat(allowed).as(file.toString()).containsAll(find(file, "(?m)^(" + RULE + ") "));
            }
        }
    }

    private Set<String> withStatus(String... statuses) {
        return this.registry.entrySet().stream()
                .filter(entry -> Set.of(statuses).contains(entry.getValue().status()))
                .map(Map.Entry::getKey)
                .collect(Collectors.toCollection(TreeSet::new));
    }

    private static Map<String, Entry> readRegistry() {
        var result = new TreeMap<String, Entry>();
        try {
            for (var line : Files.readAllLines(DOC.resolve("rules.md"))) {
                if (!line.matches("\\| " + RULE + " \\|.*")) {
                    continue;
                }
                var cells = line.split("\\|");
                assertThat(cells).as(line).hasSize(6);
                var entry = new Entry(cells[2].strip(), cells[4].strip(), cells[5].strip());
                assertThat(entry.status()).as(line).isIn("covered", "gap", "todo");
                assertThat(cells[3]).as(line).isNotBlank();
                assertThat(result.put(cells[1].strip(), entry)).as("Duplicate rule: " + line).isNull();
            }
        } catch (IOException exception) {
            throw new IllegalStateException(exception);
        }
        return result;
    }

    /** For each rule, the links to the classes that cite it with the Rule annotation, as they are written in the table. */
    private static Map<String, String> links(Path directory) {
        var result = new TreeMap<String, String>();
        try {
            for (var file : javaFiles(directory)) {
                var name = file.getFileName().toString().replace(".java", "");
                var link = "[" + name + "](" + file.toString().replace('\\', '/') + ")";
                for (var annotation : find(file, "@Rule\\(([^)]*)\\)").stream().collect(Collectors.joining()).split("\"")) {
                    if (annotation.matches(RULE) && !result.getOrDefault(annotation, "").contains(link)) {
                        result.merge(annotation, link, (left, right) -> left + ", " + right);
                    }
                }
            }
        } catch (IOException exception) {
            throw new IllegalStateException(exception);
        }
        return result;
    }

    private static List<Path> javaFiles(Path directory) throws IOException {
        try (var files = Files.walk(directory)) {
            return files.filter(file -> file.toString().endsWith(".java") && !file.toString().contains("target"))
                    .sorted(Comparator.comparing(file -> file.getFileName().toString()))
                    .toList();
        }
    }

    private static Set<String> find(Path file, String regex) throws IOException {
        return Pattern.compile(regex).matcher(Files.readString(file)).results()
                .map(result -> result.group(1))
                .collect(Collectors.toCollection(TreeSet::new));
    }

    private record Entry(String status, String implementation, String test) {
    }
}
