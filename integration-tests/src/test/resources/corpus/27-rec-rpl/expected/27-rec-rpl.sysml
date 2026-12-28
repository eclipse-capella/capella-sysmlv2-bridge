// Copyright (c) 2026 Obeo.
// This program and the accompanying materials are made available under the terms of the
// Eclipse Public License v2.0 which accompanies this distribution, and is available at
// https://www.eclipse.org/legal/epl-2.0/
//
// SPDX-License-Identifier: EPL-2.0

// Expected result of the migration of input/MappingTest-27-RecRpl.capella.
// Written by hand from the mapping rules (doc/mapping/27-ReplicableElements.md, PR #106) and the migration rule MIG-83; each REC line is justified by a rule ID.
// The lines outside REC/RPL follow the rules already checked by the other cases (STRUCT, COMP, FUNC, FPORT, CP, CE, PV, VIEW, NODE, PHYS).
occurrence def 'MappingTest-27-RecRpl' {
	// STRUCT-01: no short name, Capella has none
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
	// [V27.10] STRUCT-15, REC-09: catalog of the replicable elements
	package 'Replicable Elements' {
		// [V27.01] REC-01: the REC 'Unit Network Adapter' (two function roots, one component root)
		package 'Unit Network Adapter' {
			action def 'Configure Network' :> Function;
			action def 'Run Network Tests' :> Function;
			part def 'Network Adapter' :> Component {
				// REC-02: the functions performed by the pattern; each replica says which function it performs
				perform action 'Configure Network' : 'Replicable Elements'::'Unit Network Adapter'::'Configure Network';
				perform action 'Run Network Tests' : 'Replicable Elements'::'Unit Network Adapter'::'Run Network Tests';
				// [V27.13] REC-10: an element outside the REC (an interface of LA) is referred to by the definition; the replicas share it
				port p1 : ComponentPort {
					ref item :>> providedInterfaces = (LA::Interfaces::'Network Service');
				}
				port p2 : ComponentPort;
				doc description /*Network adapter reused in each unit.*/
				// [V27.04] REC-04: a value that a replica changes is given with default
				attribute rate : String default "100";
				part Codec : Component;
			}
		}
		// [V27.08] REC-01: the REC 'Board'
		package Board {
			part def Board :> NodeComponent {
				port eth : PhysicalPort;
			}
		}
		// [V27.09] REC-08: the REC 'Rack', composed of two replicas of 'Board'
		package Rack {
			part def Rack :> NodeComponent {
				part 'Board 1' : 'Replicable Elements'::Board::Board;
				part 'Board 2' : 'Replicable Elements'::Board::Board;
			}
		}
		// [V27.11] REC-08: the REC 'Cabinet', composed of a replica of the composed REC 'Rack' (no replica of its own); REC-12: read only, not translated
		package Cabinet {
			part def Cabinet :> NodeComponent {
				part Rack : 'Replicable Elements'::Rack::Rack;
			}
		}
		// [V27.12] REC-01: the REC 'Sensor Unit' spans LA and PA (P6: its definitions belong to no perspective);
		// MIG-9: its two roots have the same name, the second definition is renamed
		package 'Sensor Unit' {
			// [V27.14] REC-11: the purpose of the REC; REC-12: its author, environment, version and tags are not translated
			doc /*Sensor reused in each zone of the aircraft.*/
			part def Sensor :> Component;
			part def 'Sensor (2)' :> BehaviorComponent;
		}
	}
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
				// [V27.02] MIG-83: the source functions of the REC become usages typed by its definitions; REC-04: their ports are not in the REC
				action 'Configure Network' : 'Replicable Elements'::'Unit Network Adapter'::'Configure Network' {
					out 'FOP 1' [0..*] : ExchangeItem;
				}
				action 'Run Network Tests' : 'Replicable Elements'::'Unit Network Adapter'::'Run Network Tests' {
					in 'FIP 1' [0..*] : ExchangeItem;
				}
				// [V27.05] REC-02: the root functions of each replica stay in the functional breakdown, with their own names
				action 'Run Network Tests - CMU' : 'Replicable Elements'::'Unit Network Adapter'::'Run Network Tests';
				action 'Configure Network - CMU' : 'Replicable Elements'::'Unit Network Adapter'::'Configure Network';
				action 'Run Network Tests - PVDU' : 'Replicable Elements'::'Unit Network Adapter'::'Run Network Tests';
				action 'Configure Network - PVDU' : 'Replicable Elements'::'Unit Network Adapter'::'Configure Network';
				// [V27.07] degraded variant (VSU, no suffix): homonyms renamed (MIG-9)
				action 'Run Network Tests (2)' : 'Replicable Elements'::'Unit Network Adapter'::'Run Network Tests';
				action 'Configure Network (2)' : 'Replicable Elements'::'Unit Network Adapter'::'Configure Network';
				flow 'Test Config' : FunctionalExchange from 'Configure Network'.'FOP 1' to 'Run Network Tests'.'FIP 1';
			}
		}
		package Capabilities {
			private import Functions::*;
			private import Structure::*;
		}
		// [V27.13] IF-01, outside the REC: the interface provided by the port p1 of the REC and of its replicas
		package Interfaces {
			item 'Network Service' : Interface;
		}
		package Data;
		package Structure {
			private import Data::*;
			private import Functions::*;
			part 'Logical System' : Component {
				allocation : Realization allocate SA::Structure::System to self;
				view '[LAB] REC RPL' : LAB {
					expose 'Network Adapter';
					expose 'Network Adapter'::p1;
					expose 'Network Adapter'::p2;
					expose 'Root Logical Function'::'Configure Network';
					expose 'Root Logical Function'::'Run Network Tests';
					expose CMU;
					expose PVDU;
					expose PVDU::'Network Adapter - PVDU';
					expose PVDU::'Network Adapter - PVDU'::in1;
					expose PVDU::'Network Adapter - PVDU'::p2;
					expose VSU;
					expose 'Video Unit';
					expose 'Video Unit'::q;
					expose 'Root Logical Function'::'Test Config';
					expose 'Video Link';
				}
				// [V27.02] MIG-83: the source component of the REC becomes a usage typed by its definition
				part 'Network Adapter' : 'Replicable Elements'::'Unit Network Adapter'::'Network Adapter' {
					perform action :>> 'Configure Network' references 'Root Logical Function'.'Configure Network';
					perform action :>> 'Run Network Tests' references 'Root Logical Function'.'Run Network Tests';
				}
				part CMU : Component {
					// [V27.03] REC-02: a replica (Blackbox, not translated: REC-07); REC-06: the usage bears the name of the replica
					part 'Network Adapter - CMU' : 'Replicable Elements'::'Unit Network Adapter'::'Network Adapter' {
						perform action :>> 'Configure Network' references 'Root Logical Function'.'Configure Network - CMU';
						perform action :>> 'Run Network Tests' references 'Root Logical Function'.'Run Network Tests - CMU';
					}
				}
				part PVDU : Component {
					// REC-02: a replica (Inheritancy reuse, not translated: REC-07)
					part 'Network Adapter - PVDU' : 'Replicable Elements'::'Unit Network Adapter'::'Network Adapter' {
						perform action :>> 'Configure Network' references 'Root Logical Function'.'Configure Network - PVDU';
						perform action :>> 'Run Network Tests' references 'Root Logical Function'.'Run Network Tests - PVDU';
						// [V27.04] REC-04: changes made in the replica: a renamed port, a changed value, an added component
						port in1 :>> p1;
						attribute :>> rate = "250";
						part 'Extra Unit' : Component;
					}
				}
				part VSU : Component {
					// [V27.07] degraded variant: p2 removed in the replica; MIG-83 (D2): it is inherited, and reported
					part 'Network Adapter' : 'Replicable Elements'::'Unit Network Adapter'::'Network Adapter' {
						perform action :>> 'Configure Network' references 'Root Logical Function'.'Configure Network (2)';
						perform action :>> 'Run Network Tests' references 'Root Logical Function'.'Run Network Tests (2)';
					}
				}
				part 'Video Unit' : Component {
					port q : ComponentPort;
				}
				// [V27.12] MIG-83: the LA root of the REC 'Sensor Unit' becomes a usage typed by its definition
				part Sensor : 'Replicable Elements'::'Sensor Unit'::Sensor;
				// [V27.12] REC-02: the LA root of the replica 'Sensor Unit - Aft' (a REC that spans two perspectives)
				part 'Sensor - Aft' : 'Replicable Elements'::'Sensor Unit'::Sensor;
				// [V27.06] REC-03: a link from a replica to the rest of the model, through the usage ('Network Adapter - PVDU'.in1)
				interface 'Video Link' : ComponentExchange connect PVDU.'Network Adapter - PVDU'.in1 to 'Video Unit'.q;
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
				// MIG-83: the source components of the RECs become usages typed by their definitions
				part Board : 'Replicable Elements'::Board::Board;
				part Rack : 'Replicable Elements'::Rack::Rack;
				// [V27.11] MIG-83: the source component of the REC 'Cabinet' becomes a usage typed by its definition
				part Cabinet : 'Replicable Elements'::Cabinet::Cabinet;
				// [V27.12] MIG-83: the PA root of the REC 'Sensor Unit'; REC-02: the realization between its roots is written in each replica
				part Sensor : 'Replicable Elements'::'Sensor Unit'::'Sensor (2)' {
					allocation : Realization allocate LA::Structure::'Logical System'.Sensor to self;
				}
				// [V27.12] REC-02: the PA root of the replica 'Sensor Unit - Aft'
				part 'Sensor - Aft' : 'Replicable Elements'::'Sensor Unit'::'Sensor (2)' {
					allocation : Realization allocate LA::Structure::'Logical System'.'Sensor - Aft' to self;
				}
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
