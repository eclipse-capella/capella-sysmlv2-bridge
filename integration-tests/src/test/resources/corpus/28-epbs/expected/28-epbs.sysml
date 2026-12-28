// Copyright (c) 2026 Obeo.
// This program and the accompanying materials are made available under the terms of the
// Eclipse Public License v2.0 which accompanies this distribution, and is available at
// https://www.eclipse.org/legal/epl-2.0/
//
// SPDX-License-Identifier: EPL-2.0

// Expected result of the migration of input/MappingTest-28-EPBS.capella.
// Written by hand from the mapping rules (doc/mapping/28-EPBS.md, PR for #83); each EPBS line is justified by a rule ID.
// The lines outside the EPBS follow the rules already checked by the other cases (STRUCT, COMP, NODE, PHYS, VIEW, REAL).
occurrence def 'MappingTest-28-EPBS' {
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
	package 'Replicable Elements';
	package <OA> 'Operational Analysis' {
		metadata ArcadiaPackage {
			engineeringPerspective = ArcadiaEngineeringPerspective::OperationalAnalysis;
		}
		package Functions {
			private import Data::*;
			private import Interfaces::*;
			action 'Root Operational Activity' : Function;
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
				allocation : Realization allocate OA::Functions::'Root Operational Activity' to self;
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
			part System : Component;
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
			part 'Logical System' : Component {
				allocation : Realization allocate SA::Structure::System to self;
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
			part 'Physical System' : Component {
				allocation : Realization allocate LA::Structure::'Logical System' to self;
				view '[PAB] Physical System' : PAB {
					expose 'Board A';
					expose 'Board A'::eth;
					expose 'Board B';
					expose 'Board B'::eth;
					expose 'Ethernet Link';
				}
				part Cabinet : NodeComponent;
				part 'Board A' : NodeComponent {
					port eth : PhysicalPort;
				}
				part 'Board B' : NodeComponent {
					port eth : PhysicalPort;
				}
				part 'Control SW' : BehaviorComponent;
				part 'Display SW' : BehaviorComponent;
				part 'Sensor 1' : NodeComponent;
				part 'Sensor 2' : NodeComponent;
				part 'Power Supply' : NodeComponent;
				interface 'Ethernet Link' : PhysicalLink connect 'Board A'.eth to 'Board B'.eth;
			}
		}
		package Requirements;
	}
	package <EPBS> 'EPBS Architecture' {
		metadata ArcadiaPackage {
			engineeringPerspective = ArcadiaEngineeringPerspective::EPBS;
		}
		// [V28.02] CI-10: no functions, interfaces or data in the EPBS
		package Capabilities {
			private import Structure::*;
			// [V28.13] CAP-01: a capability of the EPBS; CAP-04: the configuration items involved (Capella adds them with the lifelines)
			occurrence 'Assemble Mouse' : Capability {
				ref part :>> involvedComponents = (System.Sensor, System.'Main Assembly'.'Control Software');
				// [V28.13] CAP-08, SC-01: an interface scenario of the EPBS; SC-31: a lifeline of a configuration item, as a lifeline of a component (SC-02).
				// Capella offers no message in the EPBS: no interface and no exchange item can be chosen
				action '[IS] Assemble Mouse' : Scenario {
					ref part Sensor :> System.Sensor;
					ref part 'Control Software' :> System.'Main Assembly'.'Control Software';
					// SC-21: the diagram of the scenario
					view '[IS] Assemble Mouse' : IS {
						expose Sensor;
						expose 'Control Software';
					}
				}
			}
		}
		package Structure {
			// [V28.04, V28.08] CI-07: an item with two Parts (Reuse Configuration Item) is a definition; CI-03: its identifier is its short name
			part def <'BRD-01'> Board :> ConfigurationItem {
				:>> kind = ConfigurationItemKind::HWCI;
				allocation : Realization allocate PA::Structure::'Physical System'.'Board A' to self;
				allocation : Realization allocate PA::Structure::'Physical System'.'Board B' to self;
			}
			// [V28.01] CI-01, CI-02, STRUCT-12: the root configuration item; CI-06: its realization
			part System : ConfigurationItem {
				:>> kind = ConfigurationItemKind::SystemCI;
				allocation : Realization allocate PA::Structure::'Physical System' to self;
				// [V28.14] ELEM-12, MIG-81: a constraint « x 2 » on the Part of Power Supply (number of copies as text, not interpreted, CI-05), without text
				comment 'x 2' about System::'Power Supply' /*  */
				// [V28.12] VIEW: the EPBS Architecture Blank of the root item
				view '[EAB] System' : EAB {
					expose 'Main Assembly'::Board;
					expose PA::Structure::'Physical System'::'Board A';
					expose PA::Structure::'Physical System'::'Board B';
					expose 'Main Assembly';
					expose PA::Structure::'Physical System'::Cabinet;
					expose 'Main Assembly'::'Control Software';
					expose PA::Structure::'Physical System'::'Control SW';
					expose 'Main Assembly'::'Display Software';
					expose PA::Structure::'Physical System'::'Display SW';
					expose Sensor;
					expose PA::Structure::'Physical System'::'Sensor 1';
					expose PA::Structure::'Physical System'::'Sensor 2';
					expose 'Power Supply';
					expose PA::Structure::'Physical System'::'Power Supply';
					expose 'Ethernet Cable';
					expose PA::Structure::'Physical System'::'Ethernet Link';
					expose 'Port Kit';
					expose PA::Structure::'Physical System'::'Board A'::eth;
					expose PA::Structure::'Physical System'::'Board B'::eth;
				}
				// [V28.16] VIEW-01, VIEW-02, VIEW-05: a CIBD (product tree), every configuration item it shows
				view '[CIBD] System' : CIBD {
					expose 'Main Assembly';
					expose Sensor;
					expose Software;
					expose 'Power Supply';
					expose 'Ethernet Cable';
					expose 'Port Kit';
					expose Spare;
					expose Accessories::'Mounting Kit';
					expose 'Main Assembly'::Board;
					expose 'Main Assembly'::'Control Software';
					expose 'Main Assembly'::'Display Software';
				}
				// [V28.03, V28.05] CI-04: a grouping item (Prime Item) and its items
				part 'Main Assembly' : ConfigurationItem {
					:>> kind = ConfigurationItemKind::PrimeItemCI;
					allocation : Realization allocate PA::Structure::'Physical System'.Cabinet to self;
					// [V28.08] CI-07, CI-05: a usage of the definition, with its number of copies
					part Board : Structure::Board [2];
					part <'SW 2.1'> 'Control Software' : ConfigurationItem {
						:>> kind = ConfigurationItemKind::CSCI;
						allocation : Realization allocate PA::Structure::'Physical System'.'Control SW' to self;
					}
					// [V28.11, V28.03] CI-02: an NDI item (MIG-85: reported, not turned into a reuse)
					part 'Display Software' : ConfigurationItem {
						:>> kind = ConfigurationItemKind::NDICI;
						allocation : Realization allocate PA::Structure::'Physical System'.'Display SW' to self;
					}
				}
				// [V28.06, V28.07] CI-05: one item for two copies; CI-06: it realizes two physical components
				part Sensor : ConfigurationItem [2] {
					:>> kind = ConfigurationItemKind::COTSCI;
					allocation : Realization allocate PA::Structure::'Physical System'.'Sensor 1' to self;
					allocation : Realization allocate PA::Structure::'Physical System'.'Sensor 2' to self;
				}
				// [V28.10] CI-01: a leaf item that realizes nothing (warning in Capella)
				part Software : ConfigurationItem {
					:>> kind = ConfigurationItemKind::CSCI;
				}
				// [V28.15] CI-11: the state machine of this item (Supply States) is not translated (reported)
				part <'PS-24'> 'Power Supply' : ConfigurationItem {
					:>> kind = ConfigurationItemKind::HWCI;
					allocation : Realization allocate PA::Structure::'Physical System'.'Power Supply' to self;
				}
				// [V28.07] CI-06: realization of a physical link
				part 'Ethernet Cable' : ConfigurationItem {
					:>> kind = ConfigurationItemKind::InterfaceCI;
					allocation : Realization allocate PA::Structure::'Physical System'.'Ethernet Link' to self;
				}
				// [V28.07] CI-06: realization of physical ports
				part 'Port Kit' : ConfigurationItem {
					:>> kind = ConfigurationItemKind::HWCI;
					allocation : Realization allocate PA::Structure::'Physical System'.'Board A'.eth to self;
					allocation : Realization allocate PA::Structure::'Physical System'.'Board B'.eth to self;
				}
				// [V28.06, V28.03] CI-02: kind Unset, no value; CI-05: a range of copies
				part Spare : ConfigurationItem [0..3];
				// [V28.08] CI-07: the second usage of the definition
				part Board : Structure::Board;
				// [V28.09] CI-08, PKG-09: a configuration item package
				package Accessories {
					part 'Mounting Kit' : ConfigurationItem {
						:>> kind = ConfigurationItemKind::HWCI;
					}
				}
			}
		}
		package Requirements;
	}
}
