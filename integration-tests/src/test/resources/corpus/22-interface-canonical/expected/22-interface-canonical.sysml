// Copyright (c) 2026 Obeo.
// This program and the accompanying materials are made available under the terms of the
// Eclipse Public License v2.0 which accompanies this distribution, and is available at
// https://www.eclipse.org/legal/epl-2.0/
//
// SPDX-License-Identifier: EPL-2.0

// Expected result of the migration of input/MappingTest-22-Interface.capella.
// Written by hand from the mapping rules (doc/mapping, integrated version), not generated: each line is justified by a rule ID.
// Scope of this case: section 22 Interface (IF-01 to IF-07) and the interfaces of a component port (CP-06).
// The Structure package does not import Interfaces: interfaces and exchange items are written Interfaces::<name>.
occurrence def 'MappingTest-22-Interface' {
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
			action 'Root Operational Activity' : Function;
		}
		package Capabilities {
			private import Functions::*;
			private import Structure::*;
		}
		// [V22I.01] IF-01 in the Operational Analysis (Capella allows it), with no exchange item
		package Interfaces {
			item 'Radio Protocol' : Interface;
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
				allocation : Realization allocate OA::Functions::'Root Operational Activity' to self;
			}
		}
		package Capabilities {
			private import Functions::*;
			private import Structure::*;
		}
		package Interfaces {
			item def Request :> ExchangeItem;
			item 'User Link' : Interface {
				ref item :> exchangeItems : Request [0..*];
			}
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
			}
		}
		package Capabilities {
			private import Functions::*;
			private import Structure::*;
		}
		package Interfaces {
			item def 'Raw X' :> ExchangeItem;
			item def 'Raw Y' :> ExchangeItem;
			item def Command :> ExchangeItem;
			// Created by the Capella interface transition with its exchange item; the realization of the exchange item is
			// deferred (EI-05, OP-DATA)
			// EI-05: realization of the exchange item of the System Analysis (created by the transition)
			item def Request :> ExchangeItem {
				allocation def :> Realization {
					end realized : SA::Interfaces::Request;
					end realizing : Request;
				}
			}
			// [V22I.02, V22I.07] IF-01, IF-02: two exchange items. IF-06: the send protocol of Raw X (BROADCAST, an event) and the receive
			// protocol of Raw Y (READ, a shared data) are not translated. Canonical: protocols that fit the mechanism of the item (no DWF_I_21)
			item 'Optical Data' : Interface {
				ref item :> exchangeItems : 'Raw X' [0..*];
				ref item :> exchangeItems : 'Raw Y' [0..*];
				// [V22I.05] An interface nested in an interface (Capella allows it); the mapping does not say: written as a nested
				// interface (MIG-18, to be decided)
				item Calibration : Interface {
					ref item :> exchangeItems : 'Raw X' [0..*];
				}
			}
			// [V22I.08] IF-07: mechanism and structural flag are not translated
			item 'Sensor Control' : Interface {
				ref item :> exchangeItems : Command [0..*];
			}
			// [V22I.01] IF-01 with no exchange item
			item Empty : Interface;
			// [V22I.06, V22I.02] An interface named like the exchange item Command of the same package: no Capella error, a name conflict in
			// SysML v2: the interface is renamed (MIG-9, to be decided)
			item 'Command (2)' : Interface {
				ref item :> exchangeItems : Command [0..*];
			}
			// [V22I.09] IF-04: realization of an interface (la::ContextInterfaceRealization), created by the interface transition
			item 'User Link' : Interface {
				allocation : Realization allocate SA::Interfaces::'User Link' to self;
				ref item :> exchangeItems : Request [0..*];
			}
			// [V22I.03] IF-02 with an exchange item of the System Analysis
			item Cross : Interface {
				ref item :> exchangeItems : SA::Interfaces::Request [0..*];
			}
			// [V22I.01, V22I.14, V22I.15] IF-01: an interface with no exchange item, implemented by Sensor Unit and used by Controller without port:
			// IF-05 not translated. Canonical: the sub-package has its own name (an interface and a package named Diagnostics: Capella error I_19).
			item Diagnostics : Interface;
			// [V22I.04] IF-01 in a sub-package of Interfaces
			package 'Diagnostics Pkg' {
				item def Status :> ExchangeItem;
				item Health : Interface {
					ref item :> exchangeItems : 'Diagnostics Pkg'::Status [0..*];
				}
			}
		}
		package Data;
		package Structure {
			private import Data::*;
			private import Functions::*;
			part 'Logical System' : Component {
				allocation : Realization allocate SA::Structure::System to self;
				part 'Sensor Unit' : Component {
					port 'CP 1' : ComponentPort {
						out item rawX : Interfaces::'Raw X' [0..*];
						out item rawY : Interfaces::'Raw Y' [0..*];
						// [V22I.10] CP-06, IF-03: a port that provides an interface and requires another one
						ref item :>> providedInterfaces = (Interfaces::'Optical Data');
						ref item :>> requiredInterfaces = (Interfaces::'Sensor Control');
					}
					// [V22I.11, V22I.13] CP-06: three provided interfaces, one of them nested. The port has no exchange and no allocated
					// function port: no feature is taken from the interfaces (MIG-19, to be decided)
					port Service : ComponentPort {
						in [0..*] : ExchangeItem;
						out [0..*] : ExchangeItem;
						ref item :>> providedInterfaces = (Interfaces::'Optical Data', Interfaces::Empty, Interfaces::'Optical Data'.Calibration);
					}
					// [V22I.18] CP-02: a bidirectional port whose only exchange item goes out keeps the generic feature of the other direction
					port 'Svc Out' : ComponentPort {
						out item status : Interfaces::'Diagnostics Pkg'::Status [0..*];
						in [0..*] : ExchangeItem;
					}
				}
				part Controller : Component {
					// [V22I.10] CP-06: the same interfaces with the opposite roles
					port 'CP 1' : ComponentPort {
						in item rawX : Interfaces::'Raw X' [0..*];
						in item rawY : Interfaces::'Raw Y' [0..*];
						ref item :>> providedInterfaces = (Interfaces::'Sensor Control');
						ref item :>> requiredInterfaces = (Interfaces::'Optical Data');
					}
					// [V22I.12] CP-06: two required interfaces, one in a sub-package; a port with no orientation (CP-02)
					port Diag : ComponentPort {
						ref item :>> requiredInterfaces = (Interfaces::'Diagnostics Pkg'::Health, Interfaces::'Command (2)');
					}
					// [V22I.18] CP-03: the receiving port of the same exchange
					port 'Svc In' : ComponentPort {
						in item status : Interfaces::'Diagnostics Pkg'::Status [0..*];
					}
				}
				interface Cable : ComponentExchange connect 'Sensor Unit'.'CP 1' to Controller.'CP 1' {
					// [V22I.16] CE-09, EI-02: the exchange mechanism of the exchange item is stated by the flow that conveys it
					flow : EventMechanism of Interfaces::'Raw X' from cp1.rawX to cp2.rawX;
					flow : SharedDataMechanism of Interfaces::'Raw Y' from cp1.rawY to cp2.rawY;
				}
				// [V22I.18] CE-01, CE-04: the exchange of the bidirectional port
				interface 'Service Data' : ComponentExchange connect 'Sensor Unit'.'Svc Out' to Controller.'Svc In' {
					flow of Interfaces::'Diagnostics Pkg'::Status from cp1.status to cp2.status;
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
			}
		}
		package Capabilities {
			private import Functions::*;
			private import Structure::*;
		}
		// [V22I.01] IF-01 in the Physical Architecture
		package Interfaces {
			item Bus : Interface;
		}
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
