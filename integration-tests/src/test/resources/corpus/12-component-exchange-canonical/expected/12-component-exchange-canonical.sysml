// Copyright (c) 2026 Obeo.
// This program and the accompanying materials are made available under the terms of the
// Eclipse Public License v2.0 which accompanies this distribution, and is available at
// https://www.eclipse.org/legal/epl-2.0/
//
// SPDX-License-Identifier: EPL-2.0

occurrence def 'MappingTest-12-ComponentExchange-Canonical' {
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
				view LDFB : Arcadia::LDFB {
					expose Capture;
					expose Process;
					expose Display;
					expose Sample;
					expose Result;
					// VIEW-05: every node and edge of the diagram, nested ones by a :: path ([V12C.05], [V12C.07])
					expose 'Sample Status';
					expose Analyse;
					expose Analyse::Filter;
					expose Analyse::Classify;
					expose Analyse::Feature;
				}
				action Capture : Function {
					// [V12C.08] FPORT: a function port typed by the exchange item it carries
					out 'FOP 1' : 'Sample Data';
					out 'FOP 2' [0..*] : ExchangeItem;
				}
				action Process : Function {
					in 'FIP 1' : 'Sample Data';
					out 'FOP 1' [0..*] : ExchangeItem;
					in 'FIP 2' [0..*] : ExchangeItem;
				}
				// [V12C.09] ELEM-04, ELEM-05, ELEM-06, ELEM-08, ELEM-11: summary, visible in documentation and for traceability (false), review and system identifier of Display: not translated (reported)
				action Display : Function {
					in 'FIP 1' [0..*] : ExchangeItem;
				}
				// [V12C.07] a functional exchange owned by a sub-function (Analyse), between two leaf functions allocated to two components
				action Analyse : Function {
					action Filter : Function {
						out 'FOP 1' [0..*] : ExchangeItem;
					}
					action Classify : Function {
						in 'FIP 1' [0..*] : ExchangeItem;
					}
					flow Feature : FunctionalExchange from Filter.'FOP 1' to Classify.'FIP 1';
				}
				// [V12C.01] FE-01: two functional exchanges chained through three functions (canonical)
				// [V12C.08] FE-02, FE-07: the exchange item of the functional exchange (FLOW), as a redefinition of its payload
				flow Sample : FunctionalExchange, FlowMechanism from Capture.'FOP 1' to Process.'FIP 1' {
					ref item :>> payload : 'Sample Data' [*];
				}
				flow Result : FunctionalExchange from Process.'FOP 1' to Display.'FIP 1';
				// [V12C.05] FE-01: a second functional exchange between the same two functions, allocated to the same component exchange
				flow 'Sample Status' : FunctionalExchange from Capture.'FOP 2' to Process.'FIP 2';
			}
		}
		package Capabilities {
			private import Functions::*;
			private import Structure::*;
		}
		package Interfaces {
			// [V12C.08] EI-01: an exchange item (FLOW)
			item def 'Sample Data' :> ExchangeItem;
		}
		package Data;
		package Structure {
			private import Data::*;
			private import Functions::*;
			part 'Logical System' : Component {
				allocation : Realization allocate SA::Structure::System to self;
				view LAB : Arcadia::LAB {
					expose 'Sensor Unit';
					expose 'Sensor Unit'::'CP 1';
					expose 'Root Logical Function'::Capture;
					expose Processor;
					expose Processor::'CP 1';
					expose Processor::'CP 2';
					expose Processor::'CP 3';
					expose 'Root Logical Function'::Analyse::Filter;
					expose 'Root Logical Function'::Process;
					expose Screen;
					expose Screen::'CP 1';
					expose Screen::'CP 2';
					expose 'Root Logical Function'::Analyse::Classify;
					expose 'Root Logical Function'::Display;
					expose 'Sample Link';
					expose 'Result Link';
					expose 'Root Logical Function'::Sample;
					expose 'Root Logical Function'::Result;
					expose 'Root Logical Function'::'Sample Status';
					expose 'Root Logical Function'::Analyse::Feature;
					expose 'Feature Link';
				}
				// [V12C.02] COMP-08, CP-01: one function allocated to each component; ports carry the function ports allocated to them
				part 'Sensor Unit' : Component {
					perform 'Root Logical Function'.Capture;
					port 'CP 1' : ComponentPort {
						// [V12C.08] CP-03: the port feature comes from the exchange item of its component exchange
						out item sampleData : Interfaces::'Sample Data' [0..*];
					}
					allocation : FunctionPortAllocation allocate Capture.'FOP 1' to 'CP 1';
					allocation : FunctionPortAllocation allocate Capture.'FOP 2' to 'CP 1';
				}
				part Processor : Component {
					perform 'Root Logical Function'.Process;
					// [V12C.07] COMP-08: a leaf function under a sub-function
					perform 'Root Logical Function'.Analyse.Filter;
					port 'CP 1' : ComponentPort {
						in item sampleData : Interfaces::'Sample Data' [0..*];
					}
					allocation : FunctionPortAllocation allocate Process.'FIP 1' to 'CP 1';
					allocation : FunctionPortAllocation allocate Process.'FIP 2' to 'CP 1';
					port 'CP 2' : ComponentPort {
						out [0..*] : ExchangeItem;
					}
					allocation : FunctionPortAllocation allocate Process.'FOP 1' to 'CP 2';
					port 'CP 3' : ComponentPort {
						out [0..*] : ExchangeItem;
					}
					allocation : FunctionPortAllocation allocate Filter.'FOP 1' to 'CP 3';
				}
				part Screen : Component {
					perform 'Root Logical Function'.Display;
					perform 'Root Logical Function'.Analyse.Classify;
					port 'CP 1' : ComponentPort {
						in [0..*] : ExchangeItem;
					}
					allocation : FunctionPortAllocation allocate Display.'FIP 1' to 'CP 1';
					port 'CP 2' : ComponentPort {
						in [0..*] : ExchangeItem;
					}
					allocation : FunctionPortAllocation allocate Classify.'FIP 1' to 'CP 2';
				}
				// [V12C.03] CE-01: component exchanges between ports consistent with the functional exchanges (valid in Capella)
				// [V12C.04] EA-01: each component exchange carries the functional exchange it allocates (Sample, Result)
				interface 'Sample Link' : ComponentExchange connect 'Sensor Unit'.'CP 1' to Processor.'CP 1' {
					// [V12C.08] CE-04, CE-09: the exchange item conveyed by the component exchange, flow typed by its mechanism
					flow : FlowMechanism of Interfaces::'Sample Data' from cp1.sampleData to cp2.sampleData;
					allocation : ExchangeAllocation allocate 'Root Logical Function'.Sample to self;
					// [V12C.06] EA-01, EA-02, EA-03: a second functional exchange allocated to the same component exchange
					allocation : ExchangeAllocation allocate 'Root Logical Function'.'Sample Status' to self;
				}
				interface 'Result Link' : ComponentExchange connect Processor.'CP 2' to Screen.'CP 1' {
					allocation : ExchangeAllocation allocate 'Root Logical Function'.Result to self;
				}
				// [V12C.07] EA-01: a functional exchange owned by a sub-function, designated by a feature chain from the root function
				interface 'Feature Link' : ComponentExchange connect Processor.'CP 3' to Screen.'CP 2' {
					allocation : ExchangeAllocation allocate 'Root Logical Function'.Analyse.Feature to self;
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
