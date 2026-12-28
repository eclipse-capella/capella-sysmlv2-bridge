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
import java.util.Map;
import java.util.Set;
import java.util.TreeMap;
import java.util.TreeSet;
import java.util.regex.MatchResult;
import java.util.regex.Pattern;
import java.util.stream.Collectors;

import org.junit.jupiter.api.Test;

/** Checks that every rule on components is accounted for, and that the registry says the truth about the tests. */
class ComponentRuleRegistryIT {

    private static final Path RESOURCES = Path.of("src/test/resources");

    private static final Path MAPPING = RESOURCES.resolve("spec/arcadia-library-1.0.0/doc/mapping");

    private static final Path TESTS = Path.of("../eclipse/tests");

    private static final Path DEVIATIONS = Path.of("../eclipse/official-product-it/src/test/resources/known-deviations");

    private final Map<String, String> registry = readRegistry();

    @Test
    void everyMappingRuleOnComponentsIsRegistered() throws IOException {
        var rules = new TreeSet<String>();
        rules.addAll(find(MAPPING.resolve("05-Component.md"), "(?m)^\\| <a id=\"[^\"]+\"></a>(COMP-\\d+)"));
        rules.addAll(find(MAPPING.resolve("06-NodeAndBehaviorComponents.md"), "(?m)^\\| <a id=\"[^\"]+\"></a>(NODE-\\d+)"));

        assertThat(rules).hasSizeGreaterThanOrEqualTo(13);
        assertThat(this.registry.keySet()).containsAll(rules);
    }

    @Test
    void everyMigrationRuleOnComponentsIsRegistered() throws IOException {
        var index = Files.readString(Path.of("../doc/migration-rules.md")).lines()
                .filter(line -> line.startsWith("| Component, Node and Behavior (COMP, NODE)") || line.startsWith("| General |"))
                .toList();
        assertThat(index).hasSize(2);

        var rules = index.stream()
                .flatMap(line -> Pattern.compile("\\d+").matcher(line).results())
                .map(number -> "MIG-" + number.group())
                .collect(Collectors.toSet());
        assertThat(this.registry.keySet()).containsAll(rules);
    }

    @Test
    void testedRulesMatchTheirStatus() throws IOException {
        var tested = new TreeSet<String>();
        var gaps = new TreeSet<String>();
        try (var files = Files.walk(TESTS)) {
            for (var file : files.filter(path -> path.toString().endsWith("RuleTest.java")).toList()) {
                for (var annotation : results(file, "@Rule\\(([^)]*)\\)")) {
                    Pattern.compile("[A-Z]+-\\d+").matcher(annotation.group(1)).results().map(MatchResult::group).forEach(tested::add);
                }
                gaps.addAll(find(file, "KnownGap\\.of\\(\"([A-Z]+-\\d+)\""));
            }
        }

        assertThat(tested).isEqualTo(withStatus("covered", "gap"));
        assertThat(gaps).isEqualTo(withStatus("gap"));
    }

    @Test
    void knownDeviationsOnlyConcernGaps() throws IOException {
        var allowed = withStatus("gap");
        // Functions are out of the scope of this registry.
        allowed.add("PKG-01");
        try (var files = Files.list(DEVIATIONS)) {
            for (var file : files.toList()) {
                assertThat(allowed).as(file.toString()).containsAll(find(file, "(?m)^([A-Z]+-\\d+) "));
            }
        }
    }

    private Set<String> withStatus(String... statuses) {
        return this.registry.entrySet().stream()
                .filter(entry -> Set.of(statuses).contains(entry.getValue()))
                .map(Map.Entry::getKey)
                .collect(Collectors.toCollection(TreeSet::new));
    }

    private static Map<String, String> readRegistry() {
        var result = new TreeMap<String, String>();
        try {
            for (var line : Files.readAllLines(RESOURCES.resolve("rules/component-rules.txt"))) {
                if (line.isBlank() || line.startsWith("#")) {
                    continue;
                }
                var cells = line.split("\\|");
                assertThat(cells).as(line).hasSize(3);
                assertThat(cells[1].strip()).as(line).isIn("covered", "gap", "todo");
                assertThat(cells[2]).as(line).isNotBlank();
                assertThat(result.put(cells[0].strip(), cells[1].strip())).as("Duplicate rule: " + line).isNull();
            }
        } catch (IOException exception) {
            throw new IllegalStateException(exception);
        }
        return result;
    }

    private static Set<String> find(Path file, String regex) throws IOException {
        return results(file, regex).stream().map(result -> result.group(1)).collect(Collectors.toCollection(TreeSet::new));
    }

    private static java.util.List<MatchResult> results(Path file, String regex) throws IOException {
        return Pattern.compile(regex).matcher(Files.readString(file)).results().toList();
    }
}
