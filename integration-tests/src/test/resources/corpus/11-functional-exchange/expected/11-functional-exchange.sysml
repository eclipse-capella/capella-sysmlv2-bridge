// Copyright (c) 2026 Obeo.
// This program and the accompanying materials are made available under the terms of the
// Eclipse Public License v2.0 which accompanies this distribution, and is available at
// https://www.eclipse.org/legal/epl-2.0/
//
// SPDX-License-Identifier: EPL-2.0

// Expected result of the migration of input/MappingTest-11-FunctionalExchange.capella.
// Written by hand from the mapping rules (doc/mapping, integrated version), not generated: each line is justified by a rule ID.
// Scope of this case: section 11 Functional Exchange (FE-01 to FE-07), with the realization of an exchange (REAL-01).
occurrence def 'MappingTest-11-FunctionalExchange' {
	// STRUCT-01, MIG-3: no short name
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
			// STRUCT-11, MIG-2
			action 'Root Operational Activity' : Function {
				// FE Decisions: "an Arcadia interaction links two activities directly, without ports. In SysML v2 a flow
				// links an output to an input: the two parameters exist in the model". The mapping does not name them:
				// named like the ports Capella creates (MIG-10, to be decided). A flow between the two actions themselves
				// is rejected by the pilot implementation.
				action Observe : Function {
					out 'FOP 1' [0..*] : ExchangeItem;
					out 'FOP 2' : Report;
				}
				action Decide : Function {
					in 'FIP 1' [0..*] : ExchangeItem;
					in 'FIP 2' : Report;
				}
				// [V11.02] FE-01: an interaction with no exchange item (no 'of')
				flow Situation : FunctionalExchange from Observe.'FOP 1' to Decide.'FIP 1';
				// [V11.17, V11.03] FE-02: an interaction with an exchange item; the generated parameters are typed by it (MIG-10)
				flow Briefing : FunctionalExchange from Observe.'FOP 2' to Decide.'FIP 2' {
					ref item :>> payload : Report [*];
				}
			}
		}
		package Capabilities {
			private import Functions::*;
			private import Structure::*;
		}
		// EI-01
		package Interfaces {
			item def Report :> ExchangeItem;
		}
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
				// REAL-01: created by Capella
				allocation : Realization allocate OA::Functions::'Root Operational Activity' to self;
				action Sense : Function {
					out 'FOP 1' [0..*] : ExchangeItem;
				}
				action React : Function {
					in 'FIP 1' [0..*] : ExchangeItem;
				}
				// [V11.01] FE-01, FE-03, FE-04: from an out parameter to an in parameter
				flow Alert : FunctionalExchange from Sense.'FOP 1' to React.'FIP 1';
			}
		}
		package Capabilities {
			private import Functions::*;
			private import Structure::*;
		}
		// EI-01, used by ports and an exchange of the Logical Architecture
		package Interfaces {
			item def 'Alarm Data' :> ExchangeItem;
		}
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
				// [V11.07] One output port used by two exchanges, each with its own exchange item (FPORT-04)
				action Acquire : Function {
					out 'FOP 1' [0..*] : ExchangeItem;
					ref item :> 'FOP 1' : Sample [0..*];
					ref item :> 'FOP 1' : Frame [0..*];
					// [V11.23] FPORT-03, MIG-12: an exchange item named like the port that it types is written with its qualified name
					out 'FOP 2' : Interfaces::'FOP 2';
					out 'FOP 3' [0..*] : ExchangeItem;
					out 'FOP 4' : State;
					out 'FOP 5' [0..*] : ExchangeItem;
					ref item :> 'FOP 5' : State [0..*];
					ref item :> 'FOP 5' : Command [0..*];
				}
				action Process : Function {
					action Filter : Function {
						in 'FIP 1' [0..*] : ExchangeItem;
						out 'FOP 1' : Note;
						out 'FOP 2' [0..*] : ExchangeItem;
					}
					action Smooth : Function {
						in 'FIP 1' [0..*] : ExchangeItem;
					}
					// [V11.08] FE-01: an exchange between two sub-functions is owned by their common parent, as in Capella
					// [V11.22] FE-02, MIG-12: the exchange item is named like the function that receives the exchange: qualified name
					flow Internal : FunctionalExchange from Filter.'FOP 2' to Smooth.'FIP 1' {
						ref item :>> payload : Interfaces::Smooth [*];
					}
				}
				action Display : Function {
					in 'FIP 1' : Sample;
					in 'FIP 2' : Note;
					out 'FOP 1' : Command;
					out 'FOP 2' [0..*] : ExchangeItem;
					ref item :> 'FOP 2' : Note [0..*];
					ref item :> 'FOP 2' : Sample [0..*];
					in 'FIP 3' : State;
					in 'FIP 4' [0..*] : ExchangeItem;
					ref item :> 'FIP 4' : State [0..*];
					ref item :> 'FIP 4' : Command [0..*];
				}
				action Log : Function {
					in 'FIP 1' : Command;
					in 'FIP 2' [0..*] : ExchangeItem;
					ref item :> 'FIP 2' : Note [0..*];
					ref item :> 'FIP 2' : Sample [0..*];
					in 'FIP 3' : Interfaces::'FOP 2';
					in 'FIP 4' : Frame;
				}
				// [V11.18] Created by the Capella SA-to-LA transition (REAL-01); the port realizations are not written (OP-PORT-REAL)
				// FPORT-03 and FE-02 with an exchange item of another perspective (System Analysis): qualified name
				action Sense : Function {
					allocation : Realization allocate SA::Functions::'Root System Function'.Sense to self;
					out 'FOP 1' : SA::Interfaces::'Alarm Data';
				}
				action React : Function {
					allocation : Realization allocate SA::Functions::'Root System Function'.React to self;
					in 'FIP 1' : SA::Interfaces::'Alarm Data';
				}
				// [V11.03, V11.05] FE-02: one exchange item; FE-07: its exchange mechanism (EVENT) as a second type
				flow 'Raw Data' : FunctionalExchange, EventMechanism from Acquire.'FOP 1' to Display.'FIP 1' {
					ref item :>> payload : Sample [*];
				}
				// [V11.05] FE-07: OPERATION
				flow Shown : FunctionalExchange, OperationMechanism from Display.'FOP 1' to Log.'FIP 1' {
					ref item :>> payload : Command [*];
				}
				// [V11.10, V11.04, V11.06] Two exchanges named Shown between the same functions: Capella accepts it, SysML v2 does not (same
				// namespace). The second is renamed (MIG-5, to be decided).
				// FE-06: two exchange items, one typed subset of the payload each. Note has no mechanism, Sample has EVENT:
				// a single mechanism is stated, it is written (FE-07, EI Decisions: one mechanism at most)
				flow 'Shown (2)' : FunctionalExchange, EventMechanism from Display.'FOP 2' to Log.'FIP 2' {
					ref item :> payload : Note [0..*];
					ref item :> payload : Sample [0..*];
				}
				// [V11.11, V11.01] FE-01 with the default Capella name and no exchange item
				flow 'FunctionalExchange 4' : FunctionalExchange from Acquire.'FOP 2' to Log.'FIP 3' {
					ref item :>> payload : Interfaces::'FOP 2' [*];
				}
				// [V11.09, V11.05] Source in a sub-function: the exchange is owned by the common parent, the end is a feature chain.
				// Note has no exchange mechanism (UNSET): no second type
				flow Filtered : FunctionalExchange from Process.Filter.'FOP 1' to Display.'FIP 2' {
					ref item :>> payload : Note [*];
				}
				// [V11.09] Target in a sub-function
				// [V11.21] FE-02, MIG-12: the exchange item is named like the exchange that carries it: qualified name
				flow 'To Filter' : FunctionalExchange from Acquire.'FOP 3' to Process.Filter.'FIP 1' {
					ref item :>> payload : Interfaces::'To Filter' [*];
				}
				// [V11.07, V11.05] Same output port as 'Raw Data'; FE-07: FLOW
				flow 'Raw Copy' : FunctionalExchange, FlowMechanism from Acquire.'FOP 1' to Log.'FIP 4' {
					ref item :>> payload : Frame [*];
				}
				// [V11.15] FE-07: SHARED_DATA
				flow 'Shared State' : FunctionalExchange, SharedDataMechanism from Acquire.'FOP 4' to Display.'FIP 3' {
					ref item :>> payload : State [*];
				}
				// [V11.16] FE-06 with two exchange items of different mechanisms (SHARED_DATA, OPERATION): no mechanism is written,
				// the migration reports it (EI Decisions)
				flow Mixed : FunctionalExchange from Acquire.'FOP 5' to Display.'FIP 4' {
					ref item :> payload : State [0..*];
					ref item :> payload : Command [0..*];
				}
				// [V11.12, V11.18] REAL-01: realization of an exchange (fa::FunctionalExchangeRealization), created by the transition
				flow Alert : FunctionalExchange from Sense.'FOP 1' to React.'FIP 1' {
					allocation : Realization allocate SA::Functions::'Root System Function'.Alert to self;
					ref item :>> payload : SA::Interfaces::'Alarm Data' [*];
				}
			}
			// [V11.13, V11.14] FE-05: categories in the Functions package; 'about' takes qualified names. 'Raw Data' is in two categories;
			// 'Nested Flows' lists an exchange of a sub-function. The category 'Empty' has no exchange: not written.
			metadata 'Display Flows' : ExchangeCategory about 'Root Logical Function'::'Raw Data', 'Root Logical Function'::Shown, 'Root Logical Function'::'Raw Copy';
			metadata 'Nested Flows' : ExchangeCategory about 'Root Logical Function'::Process::Internal, 'Root Logical Function'::Filtered, 'Root Logical Function'::'Raw Data';
		}
		package Capabilities {
			private import Functions::*;
			private import Structure::*;
		}
		// EI-01
		package Interfaces {
			item def Sample :> ExchangeItem;
			item def Frame :> ExchangeItem;
			item def Command :> ExchangeItem;
			item def Note :> ExchangeItem;
			item def State :> ExchangeItem;
			item def 'To Filter' :> ExchangeItem;
			item def Smooth :> ExchangeItem;
			item def 'FOP 2' :> ExchangeItem;
		}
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
				// [V11.19] Created by the Capella LA-to-PA transition: Alert in PA realizes Alert in LA, which realizes Alert in SA
				action Sense : Function {
					allocation : Realization allocate LA::Functions::'Root Logical Function'.Sense to self;
					out 'FOP 1' [0..*] : ExchangeItem;
				}
				action React : Function {
					allocation : Realization allocate LA::Functions::'Root Logical Function'.React to self;
					in 'FIP 1' [0..*] : ExchangeItem;
				}
				flow Alert : FunctionalExchange from Sense.'FOP 1' to React.'FIP 1' {
					allocation : Realization allocate LA::Functions::'Root Logical Function'.Alert to self;
					// [V11.20] REAL-01: the exchange realizes a second exchange (set in the interface of Capella)
					allocation : Realization allocate LA::Functions::'Root Logical Function'.Mixed to self;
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
			part 'Physical System' : Component {
				allocation : Realization allocate LA::Structure::'Logical System' to self;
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
