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
import static org.junit.jupiter.api.Assertions.assertFalse;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.TreeMap;

import javax.xml.parsers.DocumentBuilderFactory;

import org.eclipse.syson.sysml.Element;
import org.eclipse.syson.sysml.PartUsage;
import org.w3c.dom.Node;

/**
 * Checks the components generated for a real model, which has no expected file, against the Capella source file: each
 * Capella component gives one component with the same name, parent, flags and nature.
 *
 * The known differences are listed by rule with their number of occurrences.
 */
final class ReferenceModelComponents {

    private static final Set<String> SOURCE_TYPES = Set.of("oa:Entity", "ctx:SystemComponent", "la:LogicalComponent", "pa:PhysicalComponent");

    private ReferenceModelComponents() {
    }

    static void check(Path capella, Path generated, Path knownDeviations) throws Exception {
        var sources = new ArrayList<Source>();
        var factory = DocumentBuilderFactory.newInstance();
        factory.setFeature("http://apache.org/xml/features/disallow-doctype-decl", true);
        collect(factory.newDocumentBuilder().parse(capella.toFile()).getDocumentElement(), null, sources);
        assertFalse(sources.isEmpty(), "No component in " + capella);

        var targets = new HashMap<String, List<PartUsage>>();
        ComponentFacts.components(SysmlModels.generated(generated))
                .forEach(part -> part.getAliasIds().forEach(id -> targets.computeIfAbsent(id, key -> new ArrayList<>()).add(part)));

        var deviations = new TreeMap<String, Integer>();
        var errors = new ArrayList<String>();
        for (var source : sources) {
            var parts = targets.getOrDefault(source.id(), List.of());
            if (parts.size() != 1) {
                errors.add(source.name() + ": " + parts.size() + " components generated");
                continue;
            }
            var part = parts.getFirst();
            check(errors, source, "name", source.name(), part.getDeclaredName());
            check(errors, source, "isActor", source.actor(), ComponentFacts.flag(part, "isActor"));
            check(errors, source, "isHuman", source.human(), ComponentFacts.flag(part, "isHuman"));
            check(errors, source, "parent", source.parent() == null ? null : targets.get(source.parent()).getFirst(), parentComponent(part));
            if (!source.expectedType().equals(ComponentFacts.type(part))) {
                deviations.merge(source.typeRule() + " " + source.expectedType() + " written " + ComponentFacts.type(part), 1, Integer::sum);
            }
        }
        assertEquals(List.of(), errors);
        assertEquals(known(knownDeviations), deviations, sources.size() + " components in " + capella);
    }

    private static void check(List<String> errors, Source source, String property, Object expected, Object actual) {
        if (!java.util.Objects.equals(expected, actual)) {
            errors.add(source.name() + ": " + property + " is " + actual + " instead of " + expected);
        }
    }

    private static Map<String, Integer> known(Path file) throws IOException {
        var result = new TreeMap<String, Integer>();
        for (var line : Files.readAllLines(file)) {
            if (!line.isBlank() && !line.startsWith("#")) {
                var separator = line.lastIndexOf(": ");
                result.put(line.substring(0, separator), Integer.valueOf(line.substring(separator + 2).strip()));
            }
        }
        return result;
    }

    private static PartUsage parentComponent(PartUsage part) {
        for (Element owner = part.getOwner(); owner != null; owner = owner.getOwner()) {
            if (ComponentFacts.isComponent(owner)) {
                return (PartUsage) owner;
            }
        }
        return null;
    }

    private static void collect(org.w3c.dom.Element element, Source parent, List<Source> sources) {
        var type = element.getAttribute("xsi:type").replaceFirst("^org\\.polarsys\\.capella\\.core\\.data\\.", "");
        var current = parent;
        if (SOURCE_TYPES.contains(type)) {
            // In the Capella file, the root component is the one that is not an actor in the package of the architecture.
            var root = parent == null && !"true".equals(element.getAttribute("actor"));
            var hasNode = false;
            for (var child = element.getFirstChild(); child != null; child = child.getNextSibling()) {
                hasNode |= child instanceof org.w3c.dom.Element nested && "ownedPhysicalComponents".equals(nested.getTagName())
                        && "NODE".equals(nested.getAttribute("nature"));
            }
            current = new Source(element.getAttribute("id"), element.getAttribute("name"), parent == null ? null : parent.id(),
                    "true".equals(element.getAttribute("actor")), "true".equals(element.getAttribute("human")),
                    "pa:PhysicalComponent".equals(type) && !root, element.getAttribute("nature"), hasNode);
            sources.add(current);
        }
        for (Node child = element.getFirstChild(); child != null; child = child.getNextSibling()) {
            if (child instanceof org.w3c.dom.Element nested) {
                collect(nested, current, sources);
            }
        }
    }

    private record Source(String id, String name, String parent, boolean actor, boolean human, boolean hasNature, String nature, boolean hasNode) {

        String expectedType() {
            if (!this.hasNature) {
                return "Component";
            }
            var node = "NODE".equals(this.nature) || !"BEHAVIOR".equals(this.nature) && (this.actor || this.hasNode);
            return node ? "NodeComponent" : "BehaviorComponent";
        }

        String typeRule() {
            return switch (this.nature) {
                case "NODE" -> "NODE-01";
                case "BEHAVIOR" -> "NODE-02";
                default -> "MIG-7";
            };
        }
    }
}
