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
package org.eclipse.capella.sysmlv2.bridge.mappings.tests;

import static org.junit.jupiter.api.Assertions.fail;

/** Runs the assertions of a rule that the bridge does not follow yet, and fails as soon as the rule is followed. */
public final class KnownGap {

    private KnownGap() {
    }

    public static void of(String rule, Runnable expectedBehavior) {
        try {
            expectedBehavior.run();
        } catch (AssertionError expected) {
            return;
        }
        fail(rule + " is now followed: remove KnownGap here and set the rule to 'covered' in component-rules.txt");
    }
}
