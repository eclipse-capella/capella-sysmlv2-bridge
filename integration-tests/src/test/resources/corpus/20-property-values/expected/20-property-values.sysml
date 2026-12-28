// Copyright (c) 2026 Obeo.
// This program and the accompanying materials are made available under the terms of the
// Eclipse Public License v2.0 which accompanies this distribution, and is available at
// https://www.eclipse.org/legal/epl-2.0/
//
// SPDX-License-Identifier: EPL-2.0

occurrence def 'MappingTest-20-PropertyValues' {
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
	// ELEM-07: the metadata definition StatusInfo of the standard library is imported at the top, as the default structure does (STRUCT-01)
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
				// [V20.12] ELEM-07: status TO BE DISCUSSED
				@StatusInfo {status = StatusKind::tbc;}
				// [V20.01] PV-01: a property value of a function (string)
				attribute Owner : String = "SLA";
				action 'Move Cursor' : Function {
					// [V20.17] PV-01 (PM-20): a property value of a function port, written in the parameter; FPORT-03: no exchange item on the port
					out 'FOP 1' [0..*] : ExchangeItem {
						attribute Source : String = "function port";
					}
					// [V20.12] ELEM-03: description of a function; ELEM-07: status DRAFT
					doc description /*Moves the cursor according to the sensor data.*/
					// [V20.14] ELEM-12: a constraint written as text, with two constrained elements: a comment about them
					comment 'Cursor latency' about 'Root System Function'::'Move Cursor', Structure::System /* The cursor follows the mouse within 10 ms. */
					@StatusInfo {status = StatusKind::tbd;}
					// [V20.01] PV-01: a float value
					attribute Latency : Real = 0.0015;
					// [V20.06] PV-05: an enumeration value without value, named as its type (the type is qualified)
					attribute 'Criticality Level' : 'Property Types'::'Criticality Level';
				}
				action 'Display Cursor' : Function {
					in 'FIP 1' [0..*] : ExchangeItem;
					// [V20.21] ELEM-17: generic trace created with the Trace Manager, to an element of another perspective
					dependency from 'Root System Function'::'Display Cursor' to OA::Functions::'Root Operational Activity';
					// [V20.20] ELEM-07, MIG-70: status TODO of the project, mapped to tbd by the correspondence table
					@StatusInfo {status = StatusKind::tbd;}
				}
				// [V20.17] PV-01 (PM-20): a property value of a functional exchange, written in the flow; FE-02: its exchange item
				flow 'Cursor Position' : FunctionalExchange from 'Move Cursor'.'FOP 1' to 'Display Cursor'.'FIP 1' {
					ref item :>> payload : Position [*];
					attribute Source : String = "functional exchange";
				}
			}
		}
		package Capabilities {
			private import Functions::*;
			private import Structure::*;
			// CAP-04: Capella involves the system in a new capability
			occurrence 'Point Target' : Capability {
				ref part :>> involvedComponents = (System);
				// [V20.17] PV-01 (PM-20): a property value of a functional chain (FC-01) and of a scenario (SC-01), written in the action
				action 'Pointing Chain' : FunctionalChain {
					attribute Source : String = "functional chain";
				}
				action 'Pointing Scenario' : Scenario {
					attribute Source : String = "scenario";
				}
			}
		}
		package Interfaces {
			// [V20.17] PV-01 (PM-20): a property value of an exchange item (EI-01) and of an interface (IF-01)
			item def Position :> ExchangeItem {
				attribute Source : String = "exchange item";
			}
			item 'Cursor Interface' : Interface {
				attribute Source : String = "interface";
			}
		}
		package Data {
			// [V20.18] PV-01, PV-03 (PM-20): a property value and a group of a class (DATA-01)
			item def Measurement {
				attribute Source : String = "class";
				attribute Quality {
					attribute Accuracy : Integer = 3;
				}
			}
			// [V20.19] DATA-02: primitive classes that type properties of a component (DATA-32)
			attribute def Calibration {
				attribute gain : Real;
				attribute offset : Real;
			}
			attribute def 'Calibration Table' {
				attribute code : String;
				attribute points : Calibration [0..*] ordered;
			}
			// [V20.18] PV-01 (PM-20): a property value of a numeric type (DATA-13)
			attribute def Distance :> Integer {
				attribute Source : String = "numeric type";
			}
			// [V20.18] MIG-95: the property value of an enumeration is not written (the body of an enum def only takes values and annotations)
			enum def 'Cursor Mode';
		}
		package Structure {
			private import Data::*;
			private import Functions::*;
			// [V20.10] PKG-06: the property value owned by the Structure package is not covered by the mapping: not written
			// [V20.12] PKG-06: description and status TO BE REVIEWED of a package
			doc description /*The components of the system.*/
			@StatusInfo {status = StatusKind::tbr;}
			// [V20.11] PV-05 (decision): the type ProgressStatus of the project is not migrated as a value type
			part System : Component {
				// [V20.12] ELEM-03: description of a component; ELEM-07: status REVIEWED OK
				doc description /*The system that the mouse is.*/
				// [V20.15] ELEM-12: a constraint without name and without constrained element; MIG-81: the link of the text is replaced by the name of the element
				comment /* The Move Cursor function stays available. */
				// [V20.16] ELEM-12, MIG-81: a constraint without text, kept as an empty comment and reported
				comment 'Empty rule' /*  */
				@StatusInfo {status = StatusKind::done;}
				// [V20.06] PV-05: an enumeration type owned by the element
				enum def 'Local Level' {
					enum minor;
					enum major;
				}
				// [V20.01] PV-01: the types of the values are the standard types, imported at the top of the default structure (MIG-48)
				attribute 'Safety Class' : Integer = 2;
				// [V20.04] PV-04: the description of the value; no unit is inferred (decision "Migration from Capella")
				// [V20.19] MIG-9: the property value Mass has the name of a property of the component (DATA-32): renamed
				attribute 'Mass (2)' : Real = 0.4 {
					doc description /*Mass of the module without cable.*/
				}
				// [V20.02] a string with quotes
				attribute Supplier : String = "ACME \"Optics\" Ltd";
				attribute Certified : Boolean = true;
				// [V20.06] PV-05: an enumeration value, typed by a type of a Property Value Pkg
				attribute Criticality : 'Property Types'::'Criticality Level' = 'Property Types'::'Criticality Level'::high;
				// [V20.06] PV-05: typed by the type owned by the element
				attribute 'Local Criticality' : Structure::System::'Local Level' = Structure::System::'Local Level'::major;
				// [V20.03] MIG-48: no value stored in Capella, which shows 0
				attribute 'Empty Integer' : Integer = 0;
				// [V20.02] MIG-16: a reserved name
				attribute 'part' : String = "reserved name";
				// [V20.05, V20.02] PV-03: a group with a nested group
				attribute Budget {
					attribute Power : Real = 2.5;
					attribute Cost : Integer = -12;
					attribute Thermal {
						attribute 'Max Temperature' : Real = 85.0;
					}
				}
				attribute 'Empty Group';
				// [V20.09] PV-06: the value and the group applied from the Property Value Pkg are not translated (rarely used)
				// [V20.19] DATA-32: properties of a component, written as the properties of a class, with default
				attribute range : Distance default 10;
				attribute label : String [0..1];
				// [V20.19] DATA-32: a default value of a primitive class redefines its properties
				attribute calibration : Calibration {
					:>> gain default 2.5;
					:>> offset default 0.1;
				}
				// [V20.19] DATA-32: several values of a primitive class, each one a named attribute, then listed; a value that gives only some properties
				attribute table : 'Calibration Table' {
					:>> code default "T1";
					attribute low : Calibration {
						:>> gain = 1;
						:>> offset = 0;
					}
					attribute high : Calibration {
						:>> gain = 2;
					}
					:>> points default (low, high);
				}
				// [V20.19] DATA-32, DATA-05, MIG-25: a property typed by a class that is not primitive is a reference
				ref item reference : Measurement;
				// [V20.19] DATA-32: a property with the name of a property value of the same component
				attribute Mass : Real default 0.5;
			}
		}
		// [V20.08, V20.09] PKG-11, PV-05: a Property Value Pkg becomes a plain package, its sub-package too; PV-06: the shared value and group
		// that it owns are not translated (rarely used)
		package 'Property Types' {
			enum def 'Criticality Level' {
				enum low;
				enum medium;
				enum high;
			}
			package 'Sub Types' {
				// [V20.07] an enumeration type without literal
				enum def Maturity;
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
				// [V20.20] MIG-70: status WAITING FOR SUPPLIER of the project, absent from the correspondence table: not written, reported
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
				// [V20.13] ELEM-03: a description with rich text (bold, italic, list, link), written in Markdown
				doc description /*The **logical** system, with:

- one item
- an *emphasized* item

See [the site](https://mbse-capella.org).*/
				// [V20.12] ELEM-07: status REWORK NECESSARY
				@StatusInfo {status = StatusKind::open;}
				// [V20.19] DATA-32, DATA-11: a read-only property of a component of another perspective, typed by a type of the System Analysis
				constant attribute range : SA::Data::Distance;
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
				// [V20.12] ELEM-07: status UNDER REWORK
				@StatusInfo {status = StatusKind::open;}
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
