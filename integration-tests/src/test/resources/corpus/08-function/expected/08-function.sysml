// Copyright (c) 2026 Obeo.
// This program and the accompanying materials are made available under the terms of the
// Eclipse Public License v2.0 which accompanies this distribution, and is available at
// https://www.eclipse.org/legal/epl-2.0/
//
// SPDX-License-Identifier: EPL-2.0

// Expected result of the migration of input/MappingTest-08-Function.capella.
// Written by hand from the mapping rules (doc/mapping, integrated version), not generated: each line is justified by a rule ID.
// Scope of this case: sections 08 Function and 09 Function Port, with the exchange items they need (EI-01).
occurrence def 'MappingTest-08-Function' {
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
				// [V08.01, V08.02] FUNC-01 (oa::OperationalActivity), FUNC-02
				action Observe : Function {
					action 'Watch Screen' : Function;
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
				// STRUCT-13
				allocation : Realization allocate OA::Functions::'Root Operational Activity' to self;
				// [V08.01] FUNC-01 (ctx::SystemFunction)
				action 'Provide Data' : Function;
				// [V08.09, V08.16] FUNC-03 in System Analysis: a Route function with three ports and no exchange item yet (FPORT-03)
				action Dispatch : RouteFunction {
					in 'FIP 1' [0..*] : ExchangeItem;
					out 'FOP 1' [0..*] : ExchangeItem;
					out 'FOP 2' [0..*] : ExchangeItem;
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
				// [V08.06, V08.07, V08.11] FPORT-02, FPORT-03: an output port carrying one exchange item, typed by it (the Functions package
				// imports Interfaces::*, decision SLA 2026-12-05)
				action Acquire : Function {
					out 'FOP 1' : 'Sensor Data';
				}
				// [V08.06, V08.07] FPORT-01, FPORT-03: an input port with one exchange item; an output port with no exchange item yet
				action Process : Function {
					in 'FIP 1' : 'Sensor Data';
					out 'FOP 1' [0..*] : ExchangeItem;
				}
				// [V08.08] FPORT-04: an input port carrying two exchange items
				action Display : Function {
					in 'FIP 1' [0..*] : ExchangeItem;
					ref item :> 'FIP 1' : 'Sensor Data' [0..*];
					ref item :> 'FIP 1' : Status [0..*];
				}
				// [V08.02] FUNC-02: two levels of sub-functions
				action Monitor : Function {
					action Check : Function {
						action 'Check Level' : Function;
					}
				}
				// [V08.10] MIG-4 applied to ports: two output ports named "Out" (Capella error I_19), the second is renamed
				action Emit : Function {
					out Out [0..*] : ExchangeItem;
					out 'Out (2)' [0..*] : ExchangeItem;
				}
				// [V08.04] FUNC-03: the five routing functions, typed by the library definitions
				action 'Duplicate Data' : DuplicateFunction {
					in 'FIP 1' : 'Sensor Data';
					out 'FOP 1' : 'Sensor Data';
					out 'FOP 2' : 'Sensor Data';
				}
				action 'Split Data' : SplitFunction;
				// [V08.05] FUNC-04 (Deferred): the condition "level > threshold" is not written
				action 'Route Data' : RouteFunction;
				action 'Gather Data' : GatherFunction;
				// [V08.05] FUNC-04 (Deferred): the condition "first available source" is not written
				action 'Select Data' : SelectFunction;
				// [V08.03] PKG-01: a function package owned by a function, with a nested package
				package Utilities {
					action 'Log Data' : Function;
					package Archive {
						action Store : Function;
					}
				}
				// [V08.01, V08.12] REAL-01: created by the Capella SA-to-LA transition, with a real FunctionRealization
				action 'Provide Data' : Function {
					allocation : Realization allocate SA::Functions::'Root System Function'.'Provide Data' to self;
				}
				// [V08.15, V08.14] FPORT-04 with three exchange items, one of them in the Data package (imported by Functions);
				// FPORT-03 with an exchange item of a sub-package of Interfaces
				action Merge : Function {
					in 'FIP 1' [0..*] : ExchangeItem;
					ref item :> 'FIP 1' : 'Sensor Data' [0..*];
					ref item :> 'FIP 1' : Status [0..*];
					ref item :> 'FIP 1' : Config [0..*];
					out 'FOP 1' : Sensors::'Raw Sample';
				}
				// [V08.19] A port named like a sub-function: no Capella error, but a name conflict in SysML v2. The port is
				// renamed (MIG-9, to be decided)
				action Supervise : Function {
					out 'Alarm (2)' [0..*] : ExchangeItem;
					action Alarm : Function;
				}
				// [V08.20] A function without a name (Capella rule I_10): MIG-8, a generated name, numbered among its siblings
				action 'Function 1' : Function;
				// [V08.16, V08.18, V08.21] FUNC-03 kept by the Capella transition: the LA function is a Route function too. Its ports are
				// realizations of the SA ports (information::PortRealization): not covered by the mapping, not written.
				// REAL-01 twice: Dispatch realizes two SA functions, and SA 'Provide Data' is realized by two LA functions
				action Dispatch : RouteFunction {
					allocation : Realization allocate SA::Functions::'Root System Function'.Dispatch to self;
					allocation : Realization allocate SA::Functions::'Root System Function'.'Provide Data' to self;
					in 'FIP 1' [0..*] : ExchangeItem;
					out 'FOP 1' [0..*] : ExchangeItem;
					out 'FOP 2' [0..*] : ExchangeItem;
				}
			}
		}
		package Capabilities {
			private import Functions::*;
			private import Structure::*;
		}
		// [V08.13] EI-01: the exchange items, where Capella stores them
		package Interfaces {
			item def 'Sensor Data' :> ExchangeItem;
			item def Status :> ExchangeItem;
			// [V08.14] EI-01 in a sub-package of Interfaces
			package Sensors {
				item def 'Raw Sample' :> ExchangeItem;
			}
		}
		// [V08.14] EI-01 in the Data package
		package Data {
			item def Config :> ExchangeItem;
		}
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
				// [V08.01, V08.06] FUNC-01 (pa::PhysicalFunction), FPORT-01
				action Run : Function {
					in 'FIP 1' [0..*] : ExchangeItem;
				}
				// [V08.17] FUNC-03 in the Physical Architecture
				action 'Fan Out' : DuplicateFunction;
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
