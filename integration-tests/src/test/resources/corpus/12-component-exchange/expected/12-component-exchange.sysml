// Copyright (c) 2026 Obeo.
// This program and the accompanying materials are made available under the terms of the
// Eclipse Public License v2.0 which accompanies this distribution, and is available at
// https://www.eclipse.org/legal/epl-2.0/
//
// SPDX-License-Identifier: EPL-2.0

// Expected result of the migration of input/MappingTest-12-ComponentExchange.capella.
// Written by hand from the mapping rules (doc/mapping, integrated version), not generated: each line is justified by a rule ID.
// Scope of this case: sections 13 Component Port (CP-01 to CP-06), 12 Component Exchange (CE-01 to CE-09) and
// 14 Exchange Allocation (EA-01 to EA-03), with the realization of a component exchange (REAL-01).
// The Structure package does not import Interfaces (ArcadiaDefaultStructure): exchange items are written Interfaces::<name>.
// The names of the directed features of a port are not given by the mapping: lowerCamelCase of the exchange item, with
// In / Out when the same exchange item goes both ways (MIG-13, to be decided).
occurrence def 'MappingTest-12-ComponentExchange' {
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

	package <OA> 'Operational Analysis' {
		metadata ArcadiaPackage {
			engineeringPerspective = ArcadiaEngineeringPerspective::OperationalAnalysis;
		}
		package Functions {
			private import Data::*;
			private import Interfaces::*;
			action 'Root Operational Activity' : Function {
				action Direct : Function {
					out 'FOP 1' [0..*] : ExchangeItem;
				}
				action Act : Function {
					in 'FIP 1' [0..*] : ExchangeItem;
				}
				flow Instructions : FunctionalExchange from Direct.'FOP 1' to Act.'FIP 1';
			}
		}
		package Capabilities {
			private import Functions::*;
			private import Structure::*;
		}
		package Interfaces {
			item def Orders :> ExchangeItem;
		}
		package Data;
		package Structure {
			private import Data::*;
			private import Functions::*;
			// [V12.18] CP Decisions: a communication mean links two entities without ports; the two component ports exist in the
			// model. Their names are not given: named like the ports Capella creates, CP n (MIG-10, to be decided)
			part 'Control Center' : Component {
				perform 'Root Operational Activity'.Direct;
				port 'CP 1' : ComponentPort {
					out item orders : Interfaces::Orders [0..*];
				}
				port 'CP 2' : ComponentPort {
					in [0..*] : ExchangeItem;
				}
			}
			part 'Field Team' : Component {
				perform 'Root Operational Activity'.Act;
				port 'CP 1' : ComponentPort {
					in item orders : Interfaces::Orders [0..*];
				}
				port 'CP 2' : ComponentPort {
					out [0..*] : ExchangeItem;
				}
			}
			// [V12.18] CE-01: a communication mean is written like any other component exchange; CE-04 one flow per exchange item
			interface Radio : ComponentExchange connect 'Control Center'.'CP 1' to 'Field Team'.'CP 1' {
				flow of Interfaces::Orders from cp1.orders to cp2.orders;
				// [V12.28] EA-01: an interaction allocated to a communication mean (a communication mean is a component exchange)
				allocation : ExchangeAllocation allocate 'Root Operational Activity'.Instructions to self;
			}
			// [V12.18, V12.02] A communication mean with no exchange item: the generated ports have a placeholder feature (CP-02)
			interface Phone : ComponentExchange connect 'Field Team'.'CP 2' to 'Control Center'.'CP 2';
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
			part System : Component {
				// [V12.02] CP-02: an input port with no exchange item yet
				port 'CP 1' : ComponentPort {
					in [0..*] : ExchangeItem;
				}
			}
			part User : Component {
				:>> isActor = true;
				port 'CP 1' : ComponentPort {
					out [0..*] : ExchangeItem;
				}
			}
			// [V12.11] CE-01 between an actor and the system, owned by the Structure package as in Capella
			interface Request : ComponentExchange connect User.'CP 1' to System.'CP 1';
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
				action Measure : Function {
					out 'FOP 1' : Reading;
					out 'FOP 2' [0..*] : ExchangeItem;
				}
				action Calibrate : Function {
					in 'FIP 1' : Order;
				}
				action Process : Function {
					in 'FIP 1' : Reading;
					in 'FIP 2' [0..*] : ExchangeItem;
					in 'FIP 3' [0..*] : ExchangeItem;
					out 'FOP 1' [0..*] : ExchangeItem;
					action Check : Function {
						out 'FOP 1' [0..*] : ExchangeItem;
					}
					action Record : Function {
						in 'FIP 1' [0..*] : ExchangeItem;
					}
					flow 'Check Result' : FunctionalExchange from Check.'FOP 1' to Record.'FIP 1';
				}
				action Show : Function {
					in 'FIP 1' [0..*] : ExchangeItem;
				}
				action 'Give Orders' : Function {
					out 'FOP 1' [0..*] : ExchangeItem;
				}
				action Handle : Function {
					in 'FIP 1' [0..*] : ExchangeItem;
					out 'FOP 1' [0..*] : ExchangeItem;
				}
				// [V12.27] FE-02 and FE-07 (Reading is EVENT), allocated to Data Link (EA-01): the pair FE-02 + EA-01 raises a pilot warning, see CAS.md
				flow 'Sample Flow' : FunctionalExchange, EventMechanism from Measure.'FOP 1' to Process.'FIP 1' {
					ref item :>> payload : Reading [*];
				}
				flow 'Frame Flow' : FunctionalExchange from Measure.'FOP 2' to Process.'FIP 2';
				flow Picture : FunctionalExchange from Process.'FOP 1' to Show.'FIP 1';
				flow Orders : FunctionalExchange from 'Give Orders'.'FOP 1' to Handle.'FIP 1';
				flow 'Health Check' : FunctionalExchange from Handle.'FOP 1' to Process.'FIP 3';
			}
		}
		package Capabilities {
			private import Functions::*;
			private import Structure::*;
		}
		// [V12.23] EI-01; Frame is a name, not the keyword frame (MIG-16)
		package Interfaces {
			item def Reading :> ExchangeItem;
			item def Frame :> ExchangeItem;
			item def Order :> ExchangeItem;
			item def Health :> ExchangeItem;
			item def Video :> ExchangeItem;
		}
		package Data;
		package Structure {
			private import Data::*;
			private import Functions::*;
			part 'Logical System' : Component {
				allocation : Realization allocate SA::Structure::System to self;
				// [V12.12] Port of the system delegated to a port of Controller (CE-08): it carries the exchange item of Command
				port 'CP 4' : ComponentPort {
					in item order : Interfaces::Order [0..*];
				}
				// [V12.34] CP-04, MIG-99: the function is performed by a sub-component: reached through it (degraded variant, reported)
				allocation : FunctionPortAllocation allocate Monitor.Handle.'FIP 1' to 'CP 4';
				// Created by the Capella actor transition, with no exchange item
				port 'CP 1' : ComponentPort {
					in [0..*] : ExchangeItem;
				}
				// [V12.12, V12.13] CE-08: delegation D 5, one binding per exchange item, owned by the component of the delegated port
				bind 'CP 4'.order = Controller.'CP 6'.order;
				// [V12.33] CE-08 (second form): delegation D 7, between a port of the system and a port of Sensor that carry no exchange item: a binding of the two ports
				bind 'CP 1' = Sensor.'Unset Port';
				// [V12.32, V12.13] CE-08: delegation D 2, still owned by Controller, between Controller and Monitor which no longer nest: written in
				// the nearest common ancestor (MIG-11, to be decided)
				bind Controller.'CP 6'.order = Monitor.'CP 1'.order;
				part Sensor : Component {
					perform 'Root Logical Function'.Measure;
					perform 'Root Logical Function'.Calibrate;
					// [V12.01, V12.05, V12.06, V12.07] CP-02 IN, CP-03 from the allocated function port only (no component exchange), CP-04
					port 'In Port' : ComponentPort {
						in item order : Interfaces::Order [0..*];
					}
					allocation : FunctionPortAllocation allocate Calibrate.'FIP 1' to 'In Port';
					// [V12.01, V12.03, V12.06] CP-02 OUT, CP-03 two exchange items (from Data Link and from the allocated function port), CP-04
					port 'Out Port' : ComponentPort {
						out item reading : Interfaces::Reading [0..*];
						out item 'frame' : Interfaces::Frame [0..*];
						// [V12.30] CP-04: FOP 2 was allocated to the port by Capella when Frame Flow was allocated to Data Link
					}
					allocation : FunctionPortAllocation allocate Measure.'FOP 1' to 'Out Port';
					allocation : FunctionPortAllocation allocate Measure.'FOP 2' to 'Out Port';
					// [V12.01, V12.04] CP-02 INOUT: Health goes out (Bidir) and comes in (Echo); same exchange item both ways (MIG-13)
					port 'Both Port' : ComponentPort {
						out item healthOut : Interfaces::Health [0..*];
						in item healthIn : Interfaces::Health [0..*];
					}
					// [V12.01, V12.02] CP-02: orientation not set, no exchange item: no feature
					port 'Unset Port' : ComponentPort;
				}
				part Controller : Component {
					// [V12.30] CP-04 on the ports of Controller: the port allocations that Capella creates when a functional exchange is
					// allocated, kept even on a port that is delegated
					port 'CP 3' : ComponentPort {
						in item reading : Interfaces::Reading [0..*];
						in item 'frame' : Interfaces::Frame [0..*];
					}
					// [V12.34] CP-04, MIG-99: the function is performed by a sub-component: reached through it (degraded variant, reported)
					allocation : FunctionPortAllocation allocate Core.Process.'FIP 1' to 'CP 3';
					allocation : FunctionPortAllocation allocate Core.Process.'FIP 2' to 'CP 3';
					port 'CP 4' : ComponentPort {
						out item 'frame' : Interfaces::Frame [0..*];
					}
					// [V12.34] CP-04, MIG-99: the function is performed by a sub-component: reached through it (degraded variant, reported)
					allocation : FunctionPortAllocation allocate Core.Process.'FOP 1' to 'CP 4';
					// [V12.22] A port named like the sub-component Core: no Capella error, a name conflict in SysML v2: renamed (MIG-9)
					port 'Core (2)' : ComponentPort {
						// [V12.33] CP-03, MIG-12: the exchange item is named like the component exchange that carries it: its type is qualified
					out item video : Interfaces::Video [0..*];
					}
					port 'CP 6' : ComponentPort {
						in item order : Interfaces::Order [0..*];
					}
					// [V12.14] CE-08: delegation D 1. Capella lets a delegation convey exchange items; the mapping says a delegation
					// conveys none: the items it conveys are features of the two ports (MIG-14), here already present; the bindings come from them
					bind 'CP 3'.reading = Core.'CP 1'.reading;
					bind 'CP 3'.'frame' = Core.'CP 1'.'frame';
					part Core : Component {
						// COMP-08: Process and its sub-function Record are both allocated to Core in this model
						perform 'Root Logical Function'.Process;
						perform 'Root Logical Function'.Process.Record;
						port 'CP 1' : ComponentPort {
							in item reading : Interfaces::Reading [0..*];
							in item 'frame' : Interfaces::Frame [0..*];
						}
						port 'CP 2' : ComponentPort {
							in [0..*] : ExchangeItem;
						}
						allocation : FunctionPortAllocation allocate Process.'FIP 3' to 'CP 2';
						allocation : FunctionPortAllocation allocate Record.'FIP 1' to 'CP 2';
						port 'CP 3' : ComponentPort {
							out [0..*] : ExchangeItem;
						}
					}
					// [V12.10] CE-01: an exchange between two sub-components of Controller, owned by Controller as in Capella; no exchange item
					part Logger : Component {
						port 'CP 1' : ComponentPort {
							in [0..*] : ExchangeItem;
						}
					}
					interface 'Log Feed' : ComponentExchange connect Core.'CP 3' to Logger.'CP 1';
				}
				part Display : Component {
					perform 'Root Logical Function'.Show;
					port 'CP 1' : ComponentPort {
						in item 'frame' : Interfaces::Frame [0..*];
					}
					allocation : FunctionPortAllocation allocate Show.'FIP 1' to 'CP 1';
					port 'CP 2' : ComponentPort {
						in item video : Interfaces::Video [0..*];
					}
					port 'CP 3' : ComponentPort {
						in item health : Interfaces::Health [0..*];
					}
					port 'CP 4' : ComponentPort {
						out item health : Interfaces::Health [0..*];
					}
				}
				// [V12.31] Monitor, moved out of Controller in the interface of Capella: its part is now in the system
				part Monitor : Component {
					perform 'Root Logical Function'.Handle;
					perform 'Root Logical Function'.Process.Check;
					port 'CP 1' : ComponentPort {
						in item order : Interfaces::Order [0..*];
					}
					port 'CP 2' : ComponentPort {
						out [0..*] : ExchangeItem;
					}
					allocation : FunctionPortAllocation allocate Handle.'FOP 1' to 'CP 2';
					allocation : FunctionPortAllocation allocate Check.'FOP 1' to 'CP 2';
				}
				// [V12.08, V12.09, V12.07] CE-04: two exchange items; CE-09: each flow typed by the exchange mechanism of its exchange item
				interface 'Data Link' : ComponentExchange connect Sensor.'Out Port' to Controller.'CP 3' {
					flow : EventMechanism of Interfaces::Reading from cp1.reading to cp2.reading;
					flow : FlowMechanism of Interfaces::Frame from cp1.'frame' to cp2.'frame';
					// [V12.24] EA-01, EA-02, EA-03: two functional exchanges allocated to one component exchange
					allocation : ExchangeAllocation allocate 'Root Logical Function'.'Sample Flow' to self;
					allocation : ExchangeAllocation allocate 'Root Logical Function'.'Frame Flow' to self;
				}
				interface Video : ComponentExchange connect Controller.'CP 4' to Display.'CP 1' {
					flow : FlowMechanism of Interfaces::Frame from cp1.'frame' to cp2.'frame';
					allocation : ExchangeAllocation allocate 'Root Logical Function'.Picture to self;
				}
				// [V12.15] Two component exchanges named Video in the same component: the second is renamed (MIG-5, to be decided)
				interface 'Video (2)' : ComponentExchange connect Controller.'Core (2)' to Display.'CP 2' {
					flow of Interfaces::Video from cp1.video to cp2.video;
				}
				// [V12.08, V12.09] CE-04: Health has no exchange mechanism (UNSET): an untyped flow
				interface Bidir : ComponentExchange connect Sensor.'Both Port' to Display.'CP 3' {
					flow of Interfaces::Health from cp1.healthOut to cp2.health;
				}
				interface Echo : ComponentExchange connect Display.'CP 4' to Sensor.'Both Port' {
					flow of Interfaces::Health from cp1.health to cp2.healthIn;
				}
				// [V12.31] CE-01: Status stays owned by Controller in Capella after the move of Monitor, which Controller no longer
				// contains: written in the nearest common ancestor (MIG-11)
				interface Status : ComponentExchange connect Monitor.'CP 2' to Controller.Core.'CP 2' {
					// [V12.25, V12.26] EA-01 in a component exchange owned by a sub-component; the second functional exchange is owned
					// by a sub-function: designated by a feature chain from the root function
					allocation : ExchangeAllocation allocate 'Root Logical Function'.'Health Check' to self;
					allocation : ExchangeAllocation allocate 'Root Logical Function'.Process.'Check Result' to self;
				}
			}
			part Operator : Component {
				:>> isActor = true;
				perform 'Root Logical Function'.'Give Orders';
				port 'CP 1' : ComponentPort {
					out item order : Interfaces::Order [0..*];
				}
				allocation : FunctionPortAllocation allocate 'Give Orders'.'FOP 1' to 'CP 1';
			}
			part User : Component {
				:>> isActor = true;
				allocation : Realization allocate SA::Structure::User to self;
				port 'CP 1' : ComponentPort {
					out [0..*] : ExchangeItem;
				}
			}
			// [V12.11, V12.09] CE-01 from an actor to the system, owned by the Structure package; CE-09 OPERATION
			interface Command : ComponentExchange connect Operator.'CP 1' to 'Logical System'.'CP 4' {
				flow : OperationMechanism of Interfaces::Order from cp1.order to cp2.order;
				// [V12.25] EA-01 in a component exchange owned by the Structure package
				allocation : ExchangeAllocation allocate 'Root Logical Function'.Orders to self;
			}
			// [V12.17] REAL-01: realization of a component exchange (fa::ComponentExchangeRealization), created by the actor
			// transition; the realizations of the ports are not written (OP-PORT-REAL)
			interface Request : ComponentExchange connect User.'CP 1' to 'Logical System'.'CP 1' {
				allocation : Realization allocate SA::Structure::Request to self;
			}
			// [V12.16] CE-07: categories in the Structure package; 'about' takes qualified names. Data Link is in two categories.
			// 'Internal Links' is owned by the component Controller in Capella: moved to the Structure package (FE-05
			// Tooling requirements). The category 'Unused' has no exchange: not written.
			metadata Cables : ExchangeCategory about 'Logical System'::Video, 'Logical System'::'Video (2)', 'Logical System'::'Data Link';
			metadata 'Internal Links' : ExchangeCategory about 'Logical System'::Status, 'Logical System'::'Data Link';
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
				action Write : Function {
					out 'FOP 1' [0..*] : ExchangeItem;
				}
				action Keep : Function {
					in 'FIP 1' [0..*] : ExchangeItem;
				}
				flow Save : FunctionalExchange from Write.'FOP 1' to Keep.'FIP 1';
			}
		}
		package Capabilities {
			private import Functions::*;
			private import Structure::*;
		}
		// EI-01
		package Interfaces {
			item def Snapshot :> ExchangeItem;
		}
		package Data;
		package Structure {
			private import Data::*;
			private import Functions::*;
			part 'Physical System' : Component {
				allocation : Realization allocate LA::Structure::'Logical System' to self;
				// [V12.19] NODE-02: Behavior components of the Physical Architecture
				part Driver : BehaviorComponent {
					perform 'Root Physical Function'.Write;
					port 'CP 1' : ComponentPort {
						out item 'snapshot' : Interfaces::Snapshot [0..*];
					}
					allocation : FunctionPortAllocation allocate Write.'FOP 1' to 'CP 1';
					// [V12.21] CP-05: kind STANDARD, orientation not set: not translated, no feature
					port Service : ComponentPort;
					// [V12.20] Generated for the exchange Wired, which has no ports (MIG-15, to be decided)
					port 'CP 2' : ComponentPort {
						in [0..*] : ExchangeItem;
					}
				}
				part Store : BehaviorComponent {
					perform 'Root Physical Function'.Keep;
					port 'CP 1' : ComponentPort {
						in item 'snapshot' : Interfaces::Snapshot [0..*];
					}
					allocation : FunctionPortAllocation allocate Keep.'FIP 1' to 'CP 1';
					port 'CP 2' : ComponentPort {
						out [0..*] : ExchangeItem;
					}
				}
				// [V12.19, V12.23] CE-09: SHARED_DATA; snapshot is a keyword of SysML v2, written between quotes (MIG-16)
				interface Persist : ComponentExchange connect Driver.'CP 1' to Store.'CP 1' {
					flow : SharedDataMechanism of Interfaces::Snapshot from cp1.'snapshot' to cp2.'snapshot';
					// [V12.29] EA-01 in the Physical Architecture
					allocation : ExchangeAllocation allocate 'Root Physical Function'.Save to self;
				}
				// [V12.20] CE-06: kind ASSEMBLY, created without ports by Capella (reusable components): the mapping links two
				// ports; a port is generated at each end, as for a communication mean (MIG-15, to be decided)
				interface Wired : ComponentExchange connect Store.'CP 2' to Driver.'CP 2';
			}
		}
		package Requirements;
	}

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
