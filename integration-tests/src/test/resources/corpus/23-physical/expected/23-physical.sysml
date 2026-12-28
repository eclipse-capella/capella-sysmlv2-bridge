// Copyright (c) 2026 Obeo.
// This program and the accompanying materials are made available under the terms of the
// Eclipse Public License v2.0 which accompanies this distribution, and is available at
// https://www.eclipse.org/legal/epl-2.0/
//
// SPDX-License-Identifier: EPL-2.0

occurrence def 'MappingTest-23-Physical' {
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

	// MIG-28: the standard types that the model uses are imported at its top, as the default structure does (STRUCT-01)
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
			part System : Component {
				port 'CP 2' : ComponentPort {
					out [0..*] : ExchangeItem;
				}
				// [V23.01, V23.02, V23.16] PHYS-01: a physical port of the system, not oriented
				// PHYS-02: component port allocated by Capella when the exchange is allocated to the link
				port USB : PhysicalPort;
				allocation : ComponentPortAllocation allocate System.'CP 2' to USB;
				// [V23.18] MS-01, MS-02: a mode machine of the system with one mode (no initial state in Capella, MS-04)
				#modes exhibit state 'System State Machine' [1] {
					state connected {
	// [V23.17] ELEM-09, PV-01: a property value on a mode, written as an attribute of it
	attribute priority : Integer = 1;
}
				}
			}
			part Computer : Component {
				:>> isActor = true;
				port 'CP 2' : ComponentPort {
					in [0..*] : ExchangeItem;
				}
				// [V23.01] PHYS-01: the same name as the port of the system (different owners, no conflict)
				port USB : PhysicalPort;
				allocation : ComponentPortAllocation allocate Computer.'CP 2' to USB;
			}
			interface 'Motion Report' : ComponentExchange connect System.'CP 2' to Computer.'CP 2';
			// [V23.04, V23.16] PHYS-03: before the Physical Architecture, a physical link connects the system and an actor, in the package
			// PHYS-04: a component exchange allocated to the link between the system and an actor
			interface 'USB Cable' : PhysicalLink connect System.USB to Computer.USB {
				allocation : ComponentExchangeAllocation allocate 'Motion Report' to self;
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
				// [V23.01, V23.08] PHYS-12: the realization of the physical port, created by the transition, is deferred (OP-PORT-REAL)
				port USB : PhysicalPort;
			}
			part Computer : Component {
				:>> isActor = true;
				allocation : Realization allocate SA::Structure::Computer to self;
				port USB : PhysicalPort;
			}
			// [V23.08] PHYS-11: a physical link realizes the physical link of SA (created by the transition of the actor)
			interface 'USB Cable' : PhysicalLink connect 'Logical System'.USB to Computer.USB {
				allocation : Realization allocate SA::Structure::'USB Cable' to self;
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
				part 'Sensor Board' : NodeComponent {
					// [V23.09] DEPL-01 to DEPL-03: a Behavior Component deployed on a node
					allocation : Deployment allocate 'Physical System'.'Sensor Firmware' to self;
					// [V23.01, V23.02] PHYS-01, PHYS-02: a physical port and the two component ports allocated to it
					port 'Flex Connector' : PhysicalPort {
						// [V23.17] ELEM-09, PV-01: a property value on a physical port, written as an attribute of it
						attribute 'connector type' : String = "FFC";
					}
					allocation : ComponentPortAllocation allocate 'Physical System'.'Sensor Firmware'.'Status Out' to 'Flex Connector';
					allocation : ComponentPortAllocation allocate 'Physical System'.'Sensor Firmware'.'Data Out' to 'Flex Connector';
				}
				part 'Main Board' : NodeComponent {
					allocation : Deployment allocate 'Physical System'.'Board Monitor' to self;
					// [V23.09] DEPL-01: a Node Component deployed on a node (instead of being contained in it)
					allocation : Deployment allocate 'Physical System'.'Daughter Card' to self;
					// [V23.02] PHYS-02: component ports allocated by Capella when the links and exchanges are drawn
					port 'Flex Socket' : PhysicalPort;
					allocation : ComponentPortAllocation allocate 'Physical System'.'Board Monitor'.'Status In' to 'Flex Socket';
					allocation : ComponentPortAllocation allocate 'Physical System'.'Controller Software'.'Data In' to 'Flex Socket';
					port 'USB Connector' : PhysicalPort;
					allocation : ComponentPortAllocation allocate 'Physical System'.'Controller Software'.'Report Out' to 'USB Connector';
					// a node contained in a node
					part Microcontroller : NodeComponent {
						allocation : Deployment allocate 'Physical System'.'Controller Software' to self;
						port 'Data Pins' : PhysicalPort;
						port 'USB Pins' : PhysicalPort;
					}
					// [V23.03] PHYS-03: a link between the port of a node and the port of a node that it contains
					interface 'Flex Traces' : PhysicalLink connect 'Flex Socket' to Microcontroller.'Data Pins';
					interface 'USB Traces' : PhysicalLink connect 'USB Connector' to Microcontroller.'USB Pins';
				}
				part 'Sensor Firmware' : BehaviorComponent {
					port 'Data Out' : ComponentPort {
						// [V23.17] ELEM-09, PV-01: a property value on a component port, written as an attribute of it
						attribute protocol : String = "USB HID";
						out [0..*] : ExchangeItem;
					}
					port 'Status Out' : ComponentPort {
						out [0..*] : ExchangeItem;
					}
				}
				part 'Board Monitor' : BehaviorComponent {
					port 'Status In' : ComponentPort {
						in [0..*] : ExchangeItem;
					}
				}
				// [V23.09] the Behavior Component deployed on the actor has its part in the system, as in Capella
				part 'Mouse Driver' : BehaviorComponent {
					port 'Report In' : ComponentPort {
						in [0..*] : ExchangeItem;
					}
				}
				part 'Daughter Card' : NodeComponent {
					port 'Card Pins' : PhysicalPort;
				}
				part 'Controller Software' : BehaviorComponent {
					port 'Data In' : ComponentPort {
						in [0..*] : ExchangeItem;
					}
					port 'Report Out' : ComponentPort {
						out [0..*] : ExchangeItem;
					}
				}
				interface 'Sensor Status' : ComponentExchange connect 'Sensor Firmware'.'Status Out' to 'Board Monitor'.'Status In';
				// [V23.05] CE-01: a second component exchange on the same component ports
				interface 'Calibration Data' : ComponentExchange connect 'Sensor Firmware'.'Status Out' to 'Board Monitor'.'Status In';
				interface 'Optical Data' : ComponentExchange connect 'Sensor Firmware'.'Data Out' to 'Controller Software'.'Data In' {
					// [V23.17] ELEM-09, PV-01: a property value on a component exchange, written as an attribute of it
					attribute bandwidth : Integer = 400;
				}
				interface 'Motion Report' : ComponentExchange connect 'Controller Software'.'Report Out' to 'Mouse Driver'.'Report In';
				// [V23.03, V23.05, V23.07] PHYS-03, PHYS-04: a physical link between two nodes, carrying two component exchanges; PHYS-10: its
				// category is written at the end of the package (FE-05)
				interface 'Flex Cable' : PhysicalLink connect 'Sensor Board'.'Flex Connector' to 'Main Board'.'Flex Socket' {
					// [V23.17] ELEM-09, PV-01: a property value on a physical link, written as an attribute of it
					attribute length : Real = 0.1;
					allocation : ComponentExchangeAllocation allocate 'Physical System'.'Sensor Status' to self;
					// [V23.05] PHYS-04: the link carries a second component exchange
					allocation : ComponentExchangeAllocation allocate 'Physical System'.'Calibration Data' to self;
				}
				// [V23.03] PHYS-03: a link between a deployed node and a node contained in another node
				interface 'Card Bus' : PhysicalLink connect 'Daughter Card'.'Card Pins' to 'Main Board'.Microcontroller.'Data Pins';
				// [V23.13, V23.14] PHYS-05: a physical path; PHYS-06: its physical links, in order (one is in a node); PHYS-07: the crossed
				// components are not stored; PHYS-04: a component exchange allocated to a physical path
				item 'Sensor to Microcontroller' : PhysicalPath {
					ref :>> involvedLinksAndPaths = ('Flex Cable', 'Main Board'.'Flex Traces');
					allocation : ComponentExchangeAllocation allocate 'Physical System'.'Optical Data' to self;
				}
				// [V23.13] PHYS-05, PHYS-06: a second physical path
				item 'Microcontroller to Computer' : PhysicalPath {
					ref :>> involvedLinksAndPaths = ('Main Board'.'USB Traces', 'USB Cable');
				}
				// [V23.15] PHYS-08: a physical path that reuses the two other physical paths, in order
				item 'Sensor to Computer' : PhysicalPath {
					// [V23.17] ELEM-09, PV-01: a property value on a physical path, written as an attribute of it
					attribute redundant : Boolean = true;
					ref :>> involvedLinksAndPaths = ('Sensor to Microcontroller', 'Microcontroller to Computer');
				}
				// [V23.06] PHYS-05: an empty physical path (no link yet)
				item 'Spare Path' : PhysicalPath;
			}
			part Computer : NodeComponent {
				:>> isActor = true;
				allocation : Deployment allocate 'Physical System'.'Mouse Driver' to self;
				port 'USB Port' : PhysicalPort;
				allocation : ComponentPortAllocation allocate 'Physical System'.'Mouse Driver'.'Report In' to 'USB Port';
			}
			// [V23.04] PHYS-03: a link between a node of the system and an actor, in the package; PHYS-04
			interface 'USB Cable' : PhysicalLink connect 'Physical System'.'Main Board'.'USB Connector' to Computer.'USB Port' {
				allocation : ComponentExchangeAllocation allocate 'Physical System'.'Motion Report' to self;
			}
			// PHYS-10 (FE-05): the category of physical links, one definition for all the categories; its links in the order of the Capella model
			metadata Cables : ExchangeCategory about 'USB Cable', 'Physical System'::'Flex Cable';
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
