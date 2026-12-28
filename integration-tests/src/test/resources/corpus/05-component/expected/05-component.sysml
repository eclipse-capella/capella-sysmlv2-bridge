// Copyright (c) 2026 Obeo.
// This program and the accompanying materials are made available under the terms of the
// Eclipse Public License v2.0 which accompanies this distribution, and is available at
// https://www.eclipse.org/legal/epl-2.0/
//
// SPDX-License-Identifier: EPL-2.0

// Expected result of the migration of input/MappingTest-05-Component.capella.
// Written by hand from the mapping rules (doc/mapping), not generated: each line is justified by a rule ID.
// Scope of this case: section 05 Component, with the minimum of STRUCT, PKG, FUNC, NODE and REAL needed around it.
occurrence def 'MappingTest-05-Component' {
	// STRUCT-01: no short name, Capella has none (migration rule decided 2026-12-05)
	metadata ArcadiaPackage {
		engineeringPerspective = ArcadiaEngineeringPerspective::SystemEngineering;
	}
	private import Arcadia::*;
	private import ModelingMetadata::*;
	private import ScalarValues::*;
	private import ISQ::*;
	private import SI::*;
	private import MeasurementReferences::*;
	private import Quantities::*;

	// STRUCT-15: catalog of the replicable elements, empty here
	package 'Replicable Elements';

	// STRUCT-02
	package <OA> 'Operational Analysis' {
		metadata ArcadiaPackage {
			engineeringPerspective = ArcadiaEngineeringPerspective::OperationalAnalysis;
		}
		package Functions {
			private import Data::*;
			private import Interfaces::*;
			// STRUCT-11
			action 'Root Operational Activity' : Function {
				action 'Use Mouse' : Function;
			}
		}
		package Capabilities {
			private import Functions::*;
			private import Structure::*;
		}
		package Interfaces;
		package Data;
		package Structure {
			private import Data::*;
			private import Functions::*;
			// [V05.02] COMP-01 (oa::Entity), COMP-02, COMP-03: a human Operational Actor
			part 'Computer User' : Component {
				:>> isActor = true;
				:>> isHuman = true;
				// [V05.17] COMP-08
				perform 'Root Operational Activity'.'Use Mouse';
			}
			// [V05.01, V05.25] COMP-01 (oa::Entity): an Operational Entity, neither actor nor human
			// COMP-10 (Not translated): Office has an allocated role "Support Role" in Capella; nothing is written
			part Office : Component {
				// [V05.01] COMP-09: an entity contains an entity
				part 'Help Desk' : Component;
			}
			// [V05.03] COMP-02 alone: an Operational Actor that is not human
			part 'Network Provider' : Component {
				:>> isActor = true;
			}
		}
		package Requirements;
	}

	package <SA> 'System Analysis' {
		metadata ArcadiaPackage {
			engineeringPerspective = ArcadiaEngineeringPerspective::SystemAnalysis;
		}
		package Functions {
			private import Data::*;
			private import Interfaces::*;
			action 'Root System Function' : Function {
				// [V05.19] STRUCT-13, REAL-01 to REAL-03: default realization of the root, created by Capella with the project
				allocation : Realization allocate OA::Functions::'Root Operational Activity' to self;
				action 'Move Cursor' : Function;
				action 'Use Mouse' : Function;
			}
		}
		package Capabilities {
			private import Functions::*;
			private import Structure::*;
		}
		package Interfaces;
		package Data;
		package Structure {
			private import Data::*;
			private import Functions::*;
			// [V05.06] STRUCT-12, COMP-01 (ctx::SystemComponent)
			part System : Component {
				// [V05.17] COMP-08
				perform 'Root System Function'.'Move Cursor';
			}
			// [V05.02] COMP-02, COMP-03: a human actor
			part 'Computer User' : Component {
				:>> isActor = true;
				:>> isHuman = true;
				perform 'Root System Function'.'Use Mouse';
			}
			// [V05.03] COMP-02 alone: an actor that is not human
			part Computer : Component {
				:>> isActor = true;
			}
		}
		package Requirements;
	}

	package <LA> 'Logical Architecture' {
		metadata ArcadiaPackage {
			engineeringPerspective = ArcadiaEngineeringPerspective::LogicalArchitecture;
		}
		package Functions {
			private import Data::*;
			private import Interfaces::*;
			action 'Root Logical Function' : Function {
				allocation : Realization allocate SA::Functions::'Root System Function' to self;
				// [V05.20] REAL-05 (Not translated): in the input, SA 'Move Cursor' carries a transition trace (TransfoLink)
				// towards this function. It is not a realization: nothing is written for it.
				action 'Capture Movement' : Function;
				action 'Use Mouse' : Function;
				action 'Process Movement' : Function;
				// [V05.17] PKG-01: a function package owned by a function
				package Processing {
					action 'Filter Noise' : Function;
				}
			}
		}
		package Capabilities {
			private import Functions::*;
			private import Structure::*;
		}
		package Interfaces;
		package Data;
		package Structure {
			private import Data::*;
			private import Functions::*;
			// [V05.06, V05.19] STRUCT-12, STRUCT-13
			part 'Logical System' : Component {
				allocation : Realization allocate SA::Structure::System to self;
				// [V05.07] COMP-01 (la::LogicalComponent), COMP-09: sub-component
				part 'Optical Sensor Unit' : Component {
					// [V05.17] COMP-08
					perform 'Root Logical Function'.'Capture Movement';
					// [V05.07] COMP-09: second level
					part 'Lens Assembly' : Component;
					// [V05.08] COMP-09, COMP-02: a component contains an actor
					part 'Calibration Bench' : Component {
						:>> isActor = true;
					}
					// [V05.23] COMP-09 (open point): a second Part typed by the component 'Wheel Part' (reuse).
					// The mapping does not cover it: nothing is written for this Part.
				}
				// [V05.09] PKG-05: a component package owned by a component
				package Electronics {
					// [V05.05] COMP-03 on a component with a sub-component: breaks a tooling rule, migrated as it is
					part Controller : Component {
						:>> isHuman = true;
						// [V05.17] COMP-08: several allocated functions, one in a function package (PKG-01)
						perform 'Root Logical Function'.'Process Movement';
						perform 'Root Logical Function'::Processing::'Filter Noise';
						part Watchdog : Component;
					}
				}
				// [V05.04] COMP-03 alone: a human component that is not an actor
				// [V05.26] PKG-12: an interface package and a data package owned by the component (empty): not translated
				part 'Operator Team' : Component {
					:>> isHuman = true;
				}
				// [V05.21] MIG-4: two sibling components named "Sensor" (Capella error I_19): the second is renamed
				part Sensor : Component;
				part 'Sensor (2)' : Component;
				// [V05.22] ELEM-02: quotes, apostrophe, accent and a final space are kept in the name
				part 'Mouse "Pro" l\'édition ' : Component;
				// [V05.23] COMP-09: the first Part of a component typed by two Parts. Capella keeps the Part name equal to
				// the component name (the component, created as "Scroll Wheel", follows the renamed Part)
				part 'Wheel Part' : Component;
			}
			part 'Computer User' : Component {
				:>> isActor = true;
				:>> isHuman = true;
				perform 'Root Logical Function'.'Use Mouse';
				// [V05.24, V05.20] COMP-07 (Deferred): in Capella this actor specializes 'Generic Host'; nothing is written
				// REAL-05 (Not translated): same as above, a transition trace from SA 'Computer User', nothing written
			}
			// [V05.11] COMP-06 (Deferred): the Capella actor is abstract, nothing is written for it
			part 'Generic Host' : Component {
				:>> isActor = true;
				// [V05.08] COMP-09: an actor contains a component
				part 'Host Driver' : Component;
			}
			// [V05.10] PKG-05: a package in a package of the Structure. Capella only offers actors there.
			package Peripherals {
				package Wireless {
					part 'Wireless Receiver' : Component {
						:>> isActor = true;
					}
				}
			}
		}
		package Requirements;
	}

	package <PA> 'Physical Architecture' {
		metadata ArcadiaPackage {
			engineeringPerspective = ArcadiaEngineeringPerspective::PhysicalArchitecture;
		}
		package Functions {
			private import Data::*;
			private import Interfaces::*;
			action 'Root Physical Function' : Function {
				allocation : Realization allocate LA::Functions::'Root Logical Function' to self;
				action 'Run Firmware' : Function;
			}
		}
		package Capabilities {
			private import Functions::*;
			private import Structure::*;
		}
		package Interfaces;
		package Data;
		package Structure {
			private import Data::*;
			private import Functions::*;
			// [V05.06] NODE-03: the root keeps the plain type
			part 'Physical System' : Component {
				allocation : Realization allocate LA::Structure::'Logical System' to self;
				// [V05.12, V05.16] COMP-04, NODE-01. COMP-05 (Not translated): kind = HARDWARE is not carried over
				part 'Mouse PCB' : NodeComponent {
					// [V05.13] COMP-09, NODE-01: a Node contained in a Node
					part 'PCB Connector' : NodeComponent;
				}
				// [V05.12, V05.16] COMP-04, NODE-02. COMP-05 (Not translated): kind = SOFTWARE is not carried over
				part 'Mouse Firmware' : BehaviorComponent {
					perform 'Root Physical Function'.'Run Firmware';
					// [V05.13] COMP-09, NODE-02: a Behavior contained in a Behavior
					part 'Driver Module' : BehaviorComponent;
					// [V05.15] NODE-02 (PR #74): an actor created in a Behavior Component is a Behavior Component
					part 'Firmware Updater' : BehaviorComponent {
						:>> isActor = true;
					}
				}
				// [V05.18] NODE-02, REAL-01: created by the Capella LA-to-PA transition, which creates a real
				// ComponentRealization towards the LA component (and a transition trace on the Part: REAL-05)
				part Sensor : BehaviorComponent {
					allocation : Realization allocate LA::Structure::'Logical System'.Sensor to self;
				}
			}
			// [V05.14] NODE-01: the actors of the Physical Architecture are Node Components
			part 'Computer User' : NodeComponent {
				:>> isActor = true;
				:>> isHuman = true;
			}
			// [V05.14] NODE-02: a physical actor of nature Behavior
			part 'Host Software' : BehaviorComponent {
				:>> isActor = true;
			}
		}
		package Requirements;
	}

	// EPBS: Deferred (OP-EPBS). Default structure only.
	package <EPBS> 'EPBS Architecture' {
		metadata ArcadiaPackage {
			engineeringPerspective = ArcadiaEngineeringPerspective::EPBS;
		}
		// CI-10: no functions, interfaces or data in the EPBS
		package Capabilities {
			private import Structure::*;
		}
		package Structure {
			// CI-01, CI-02, STRUCT-12: the root configuration item of the Capella model; CI-06: its realization
			part System : ConfigurationItem {
				:>> kind = ConfigurationItemKind::SystemCI;
				allocation : Realization allocate PA::Structure::'Physical System' to self;
			}
		}
		package Requirements;
	}
}
