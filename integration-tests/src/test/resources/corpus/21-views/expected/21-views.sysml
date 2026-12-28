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
				// [V21.01, V21.02, V21.04] VIEW-05: a diagram attached to a function is owned by it
				view SDFB : Arcadia::SDFB;
			}
		}
		package Capabilities {
			private import Functions::*;
			private import Structure::*;
			// [V21.01, V21.02, V21.04] VIEW-05: a diagram attached to a package is owned by it
			view MCB : Arcadia::MCB;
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
				// PHYS-01: a physical port of the system, not oriented
				// PHYS-02: component port allocated by Capella when the exchange is allocated to the link
				port USB : PhysicalPort;
				allocation : ComponentPortAllocation allocate System.'CP 2' to USB;
				// MS-01, MS-02: a mode machine of the system with one mode (no initial state in Capella, MS-04)
				#modes exhibit state 'System State Machine' [1] {
					state connected {
	// ELEM-09, PV-01: a property value on a mode, written as an attribute of it
	attribute priority : Integer = 1;
}
					// [V21.12] VIEW-05: a Mode State Machine diagram attached to the default region; a single region is not an element
					// (MS-03): the view goes in the machine that owns the region (MIG-51, to be decided)
					view 'System modes' : MSM {
						expose Structure::System::'System State Machine'::connected;
					}
				}
				// [V21.01, V21.02, V21.04, V21.08] VIEW-01 to VIEW-06: a diagram attached to the system; MIG-49: named as its kind, the type is qualified
				view SAB : Arcadia::SAB {
					// [V21.05] VIEW-06: the elements shown, as qualified names (expose does not take a feature chain)
					expose USB;
					expose 'CP 2';
					expose Computer;
					expose Computer::USB;
					expose Computer::'CP 2';
					expose 'USB Cable';
					expose 'Motion Report';
				}
			}
			part Computer : Component {
				:>> isActor = true;
				port 'CP 2' : ComponentPort {
					in [0..*] : ExchangeItem;
				}
				// PHYS-01: the same name as the port of the system (different owners, no conflict)
				port USB : PhysicalPort;
				allocation : ComponentPortAllocation allocate Computer.'CP 2' to USB;
			}
			interface 'Motion Report' : ComponentExchange connect System.'CP 2' to Computer.'CP 2';
			// PHYS-03: before the Physical Architecture, a physical link connects the system and an actor, in the package
			// PHYS-04: a component exchange allocated to the link between the system and an actor
			interface 'USB Cable' : PhysicalLink connect System.USB to Computer.USB {
				allocation : ComponentExchangeAllocation allocate 'Motion Report' to self;
			}
		}
		// [V21.10] VIEW-08: the legacy Modes and States diagram 'Old modes', on the default region of the system, is not translated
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
				// PHYS-12: the realization of the physical port, created by the transition, is deferred (OP-PORT-REAL)
				port USB : PhysicalPort;
			}
			part Computer : Component {
				:>> isActor = true;
				allocation : Realization allocate SA::Structure::Computer to self;
				port USB : PhysicalPort;
			}
			// PHYS-11: a physical link realizes the physical link of SA (created by the transition of the actor)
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
		package Data {
			// [V21.13] VIEW-05: a class diagram attached to the Data package of the perspective, owned by it
			view 'PA classes' : CDB;
		}
		package Structure {
			private import Data::*;
			private import Functions::*;
			part 'Physical System' : Component {
				allocation : Realization allocate LA::Structure::'Logical System' to self;
				// [V21.01, V21.03, V21.04, V21.05, V21.06] VIEW-01 to VIEW-06: the elements of the diagram, nested ones with their owner; VIEW-06: the allocations of
				// component ports to physical ports, drawn as edges, are relations and are not exposed
				view PAB : Arcadia::PAB {
					expose 'Sensor Board';
					expose 'Sensor Board'::'Flex Connector';
					expose 'Sensor Firmware';
					expose 'Sensor Firmware'::'Data Out';
					expose 'Sensor Firmware'::'Status Out';
					expose 'Main Board';
					expose 'Main Board'::'Flex Socket';
					expose 'Main Board'::'USB Connector';
					expose 'Main Board'::Microcontroller;
					expose 'Main Board'::Microcontroller::'Data Pins';
					expose 'Main Board'::Microcontroller::'USB Pins';
					expose 'Controller Software';
					expose 'Controller Software'::'Data In';
					expose 'Controller Software'::'Report Out';
					expose 'Board Monitor';
					expose 'Board Monitor'::'Status In';
					expose 'Daughter Card';
					expose 'Daughter Card'::'Card Pins';
					expose Computer;
					expose Computer::'USB Port';
					expose 'Mouse Driver';
					expose 'Mouse Driver'::'Report In';
					expose 'Sensor Status';
					expose 'Calibration Data';
					expose 'Flex Cable';
					expose 'Main Board'::'Flex Traces';
					expose 'Main Board'::'USB Traces';
					expose 'USB Cable';
					expose 'Card Bus';
					expose 'Optical Data';
					expose 'Motion Report';
				}
				// [V21.01, V21.02] a breakdown diagram (GeneralView kind)
				view PCBD : Arcadia::PCBD {
					expose 'Sensor Board';
					expose 'Main Board';
					expose 'Sensor Firmware';
					expose 'Board Monitor';
					expose 'Mouse Driver';
					expose 'Daughter Card';
					expose 'Controller Software';
					expose 'Main Board'::Microcontroller;
				}
				// [V21.03, V21.07] MIG-9: a second diagram with the same name on the same element; empty diagram, no expose
				view 'PAB (2)' : Arcadia::PAB;
				part 'Sensor Board' : NodeComponent {
					// DEPL-01 to DEPL-03: a Behavior Component deployed on a node
					allocation : Deployment allocate 'Physical System'.'Sensor Firmware' to self;
					// PHYS-01, PHYS-02: a physical port and the two component ports allocated to it
					port 'Flex Connector' : PhysicalPort {
						// ELEM-09, PV-01: a property value on a physical port, written as an attribute of it
						attribute 'connector type' : String = "FFC";
					}
					allocation : ComponentPortAllocation allocate 'Physical System'.'Sensor Firmware'.'Status Out' to 'Flex Connector';
					allocation : ComponentPortAllocation allocate 'Physical System'.'Sensor Firmware'.'Data Out' to 'Flex Connector';
				}
				part 'Main Board' : NodeComponent {
					allocation : Deployment allocate 'Physical System'.'Board Monitor' to self;
					// DEPL-01: a Node Component deployed on a node (instead of being contained in it)
					allocation : Deployment allocate 'Physical System'.'Daughter Card' to self;
					// PHYS-02: component ports allocated by Capella when the links and exchanges are drawn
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
					// PHYS-03: a link between the port of a node and the port of a node that it contains
					interface 'Flex Traces' : PhysicalLink connect 'Flex Socket' to Microcontroller.'Data Pins';
					interface 'USB Traces' : PhysicalLink connect 'USB Connector' to Microcontroller.'USB Pins';
				}
				part 'Sensor Firmware' : BehaviorComponent {
					port 'Data Out' : ComponentPort {
						// ELEM-09, PV-01: a property value on a component port, written as an attribute of it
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
				// the Behavior Component deployed on the actor has its part in the system, as in Capella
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
				// CE-01: a second component exchange on the same component ports
				interface 'Calibration Data' : ComponentExchange connect 'Sensor Firmware'.'Status Out' to 'Board Monitor'.'Status In';
				interface 'Optical Data' : ComponentExchange connect 'Sensor Firmware'.'Data Out' to 'Controller Software'.'Data In' {
					// ELEM-09, PV-01: a property value on a component exchange, written as an attribute of it
					attribute bandwidth : Integer = 400;
				}
				interface 'Motion Report' : ComponentExchange connect 'Controller Software'.'Report Out' to 'Mouse Driver'.'Report In';
				// PHYS-03, PHYS-04: a physical link between two nodes, carrying two component exchanges; PHYS-10: its
				// category is written at the end of the package (FE-05)
				interface 'Flex Cable' : PhysicalLink connect 'Sensor Board'.'Flex Connector' to 'Main Board'.'Flex Socket' {
					// ELEM-09, PV-01: a property value on a physical link, written as an attribute of it
					attribute length : Real = 0.1;
					allocation : ComponentExchangeAllocation allocate 'Physical System'.'Sensor Status' to self;
					// PHYS-04: the link carries a second component exchange
					allocation : ComponentExchangeAllocation allocate 'Physical System'.'Calibration Data' to self;
				}
				// PHYS-03: a link between a deployed node and a node contained in another node
				interface 'Card Bus' : PhysicalLink connect 'Daughter Card'.'Card Pins' to 'Main Board'.Microcontroller.'Data Pins';
				// PHYS-05: a physical path; PHYS-06: its physical links, in order (one is in a node); PHYS-07: the crossed
				// components are not stored; PHYS-04: a component exchange allocated to a physical path
				item 'Sensor to Microcontroller' : PhysicalPath {
					ref :>> involvedLinksAndPaths = ('Flex Cable', 'Main Board'.'Flex Traces');
					allocation : ComponentExchangeAllocation allocate 'Physical System'.'Optical Data' to self;
					// [V21.01, V21.04, V21.11] VIEW-05: a diagram attached to a physical path; MIG-49: named as its kind
					view PPD : Arcadia::PPD {
						// P-27, VIEW-06: a PPD exposes the physical links and paths involved in its path
						expose 'Physical System'::'Flex Cable';
						expose 'Physical System'::'Main Board'::'Flex Traces';
					}
				}
				// PHYS-05, PHYS-06: a second physical path
				item 'Microcontroller to Computer' : PhysicalPath {
					ref :>> involvedLinksAndPaths = ('Main Board'.'USB Traces', 'USB Cable');
					// [V21.11] VIEW-01, VIEW-02, VIEW-05: a physical path diagram of the path
					view 'PPD 2' : PPD {
						expose 'Physical System'::'Main Board'::'USB Traces';
						expose 'USB Cable';
					}
				}
				// PHYS-08: a physical path that reuses the two other physical paths, in order
				item 'Sensor to Computer' : PhysicalPath {
					// ELEM-09, PV-01: a property value on a physical path, written as an attribute of it
					attribute redundant : Boolean = true;
					ref :>> involvedLinksAndPaths = ('Sensor to Microcontroller', 'Microcontroller to Computer');
					view 'PPD 3' : PPD {
						expose 'Physical System'::'Sensor to Microcontroller';
						expose 'Physical System'::'Microcontroller to Computer';
					}
				}
				// PHYS-05: an empty physical path (no link yet)
				item 'Spare Path' : PhysicalPath;
			}
			part Computer : NodeComponent {
				:>> isActor = true;
				allocation : Deployment allocate 'Physical System'.'Mouse Driver' to self;
				port 'USB Port' : PhysicalPort;
				allocation : ComponentPortAllocation allocate 'Physical System'.'Mouse Driver'.'Report In' to 'USB Port';
			}
			// PHYS-03: a link between a node of the system and an actor, in the package; PHYS-04
			interface 'USB Cable' : PhysicalLink connect 'Physical System'.'Main Board'.'USB Connector' to Computer.'USB Port' {
				allocation : ComponentExchangeAllocation allocate 'Physical System'.'Motion Report' to self;
			}
			// PHYS-10 (FE-05): the category of physical links, one definition for all the categories; its links in the order of the Capella model
			metadata Cables : ExchangeCategory about 'USB Cable', 'Physical System'::'Flex Cable';
		}
		// [V21.09] VIEW-09: a matrix (Physical Components/Actors - Physical Functions) attached to the Physical Architecture and owned
		// by its package; VIEW-06: the exposed elements are its lines and columns, written with qualified names
		view 'Components and Functions' : Matrix {
			expose Structure::'Physical System';
			expose Structure::'Physical System'::'Sensor Board';
			expose Structure::'Physical System'::'Main Board';
			expose Structure::'Physical System'::'Main Board'::Microcontroller;
			expose Structure::'Physical System'::'Sensor Firmware';
			expose Structure::'Physical System'::'Board Monitor';
			expose Structure::'Physical System'::'Mouse Driver';
			expose Structure::'Physical System'::'Daughter Card';
			expose Structure::'Physical System'::'Controller Software';
			expose Structure::Computer;
			expose Functions::'Root Physical Function';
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
