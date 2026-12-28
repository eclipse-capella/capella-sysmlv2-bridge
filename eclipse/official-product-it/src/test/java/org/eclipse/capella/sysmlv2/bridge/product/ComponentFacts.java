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

import java.util.ArrayDeque;
import java.util.ArrayList;
import java.util.List;
import java.util.Objects;
import java.util.Optional;
import java.util.Set;
import java.util.stream.Stream;

import org.eclipse.emf.ecore.EObject;
import org.eclipse.syson.sysml.AllocationUsage;
import org.eclipse.syson.sysml.ConnectionUsage;
import org.eclipse.syson.sysml.Element;
import org.eclipse.syson.sysml.EndFeatureMembership;
import org.eclipse.syson.sysml.Feature;
import org.eclipse.syson.sysml.FeatureChaining;
import org.eclipse.syson.sysml.FeatureTyping;
import org.eclipse.syson.sysml.FeatureValue;
import org.eclipse.syson.sysml.LiteralBoolean;
import org.eclipse.syson.sysml.OccurrenceDefinition;
import org.eclipse.syson.sysml.Package;
import org.eclipse.syson.sysml.PartUsage;
import org.eclipse.syson.sysml.PerformActionUsage;
import org.eclipse.syson.sysml.Redefinition;
import org.eclipse.syson.sysml.ReferenceSubsetting;

/**
 * Describes the components of a SysML v2 model as sorted lines of text, so that a generated model can be compared with
 * an expected one without depending on identifiers, order, comments or the way references are written.
 *
 * Repeated lines are kept: two homonyms are two components. The EPBS is out of scope.
 */
final class ComponentFacts {

    private static final Set<String> COMPONENT_TYPES = Set.of("Component", "NodeComponent", "BehaviorComponent");

    private final List<String> facts = new ArrayList<>();

    private ComponentFacts() {
    }

    static List<String> of(EObject root) {
        var result = new ComponentFacts();
        root.eAllContents().forEachRemaining(result::visit);
        return result.facts.stream().filter(fact -> !fact.contains("EPBS Architecture")).sorted().toList();
    }

    static List<PartUsage> components(EObject root) {
        var result = new ArrayList<PartUsage>();
        root.eAllContents().forEachRemaining(object -> {
            if (isComponent(object)) {
                result.add((PartUsage) object);
            }
        });
        return result;
    }

    static String type(Feature feature) {
        return feature.getOwnedRelationship().stream()
                .filter(FeatureTyping.class::isInstance)
                .map(typing -> ((FeatureTyping) typing).getType())
                .map(type -> type == null ? "<unresolved>" : String.valueOf(type.getName()))
                .findFirst().orElse("<untyped>");
    }

    static boolean flag(PartUsage part, String name) {
        return part.getOwnedFeature().stream()
                .filter(feature -> feature.getOwnedRelationship().stream()
                        .filter(Redefinition.class::isInstance)
                        .map(redefinition -> ((Redefinition) redefinition).getRedefinedFeature())
                        .anyMatch(redefined -> redefined != null && name.equals(redefined.getName())))
                .flatMap(feature -> feature.getOwnedRelationship().stream())
                .filter(FeatureValue.class::isInstance)
                .map(value -> ((FeatureValue) value).getValue())
                .filter(LiteralBoolean.class::isInstance)
                .anyMatch(value -> ((LiteralBoolean) value).isValue());
    }

    static boolean isComponent(Object object) {
        return object instanceof PartUsage part && !(part instanceof ConnectionUsage) && COMPONENT_TYPES.contains(type(part));
    }

    private void visit(EObject object) {
        if (object instanceof Package pkg && isInStructure(pkg)) {
            facts.add("package " + path(pkg));
        } else if (isComponent(object)) {
            var part = (PartUsage) object;
            facts.add("component " + path(part) + " : " + type(part));
            for (var name : List.of("isActor", "isHuman")) {
                if (flag(part, name)) {
                    facts.add(name + " " + path(part));
                }
            }
        } else if (object instanceof PerformActionUsage perform && isComponent(perform.getOwner())) {
            facts.add("perform " + path(perform.getOwner()) + " -> " + referenced(perform).map(ComponentFacts::path).orElse("<unresolved>"));
        } else if (object instanceof AllocationUsage allocation && "Realization".equals(type(allocation)) && isComponent(allocation.getOwner())) {
            var owner = allocation.getOwner();
            allocation.getOwnedRelationship().stream()
                    .filter(EndFeatureMembership.class::isInstance)
                    .flatMap(membership -> membership.getOwnedRelatedElement().stream())
                    .flatMap(end -> referenced((Feature) end).stream())
                    .filter(end -> end != owner && !"self".equals(end.getName()))
                    .forEach(end -> facts.add("realization " + path(owner) + " -> " + path(end)));
        }
    }

    private static Optional<Feature> referenced(Feature reference) {
        return reference.getOwnedRelationship().stream()
                .filter(ReferenceSubsetting.class::isInstance)
                .map(subsetting -> ((ReferenceSubsetting) subsetting).getReferencedFeature())
                .filter(Objects::nonNull)
                .map(ComponentFacts::lastOfChain)
                .findFirst();
    }

    private static Feature lastOfChain(Feature feature) {
        var chain = feature.getOwnedRelationship().stream()
                .filter(FeatureChaining.class::isInstance)
                .map(chaining -> ((FeatureChaining) chaining).getChainingFeature())
                .filter(Objects::nonNull)
                .toList();
        return chain.isEmpty() ? feature : chain.getLast();
    }

    private static boolean isInStructure(Package pkg) {
        return Stream.iterate(pkg.getOwner(), Objects::nonNull, Element::getOwner)
                .anyMatch(owner -> owner instanceof Package && "Structure".equals(owner.getDeclaredName()));
    }

    private static String path(Element element) {
        var names = new ArrayDeque<String>();
        for (var current = element; current != null && !(current instanceof OccurrenceDefinition); current = current.getOwner()) {
            names.addFirst(String.valueOf(current.getDeclaredName()));
        }
        return String.join(" / ", names);
    }
}
