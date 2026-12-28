// Copyright (c) 2026 Obeo.
// This program and the accompanying materials are made available under the terms of the
// Eclipse Public License v2.0 which accompanies this distribution, and is available at
// https://www.eclipse.org/legal/epl-2.0/
//
// SPDX-License-Identifier: EPL-2.0

occurrence def 'MappingTest-18-CapabilityMission' {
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
			action 'Root Operational Activity' : Function {
				// [V18.19] VIEW-01, VIEW-02, VIEW-05, VIEW-06: the diagrams of the model (its .aird), each a view exposing the elements it shows, relations not exposed
				view OAIB : Arcadia::OAIB {
					expose 'Point at Document';
					expose 'Show Document';
					expose 'Document Request';
				}
				action 'Point at Document' : Function {
					out 'FOP 1' [0..*] : ExchangeItem;
				}
				action 'Show Document' : Function {
					in 'FIP 1' [0..*] : ExchangeItem;
				}
				flow 'Document Request' : FunctionalExchange from 'Point at Document'.'FOP 1' to 'Show Document'.'FIP 1';
			}
		}
		package Capabilities {
			private import Functions::*;
			private import Structure::*;
			// [V18.01, V18.02] CAP-01: an operational capability; CAP-04: involved entities (an entity and an actor)
			occurrence 'Navigate Documents' : Capability {
				ref part :>> involvedComponents = (Office, Clerk);
				// [V18.04] CAP-03: an operational process owned by the capability is an action nested in it (its involvement is not written)
				action 'browse process' : FunctionalChain {
					perform action 'Show Document' references 'Root Operational Activity'.'Show Document' :> involvedFunctions;
					perform action 'Point at Document' references 'Root Operational Activity'.'Point at Document' :> involvedFunctions;
					flow :> 'Root Operational Activity'.'Document Request', involvedFunctionalExchanges from 'Point at Document'.'FOP 1' to 'Show Document'.'FIP 1';
				}
				// [V18.06] CAP-07: included capability
				ref occurrence :>> includedCapabilities = ('Read Documents');
			}
			occurrence 'Read Documents' : Capability;
			view OCB : Arcadia::OCB {
				expose Capabilities::'Navigate Documents';
				expose Capabilities::'Read Documents';
				expose Structure::Office;
				expose Structure::Clerk;
			}
		}
		package Interfaces;
		package Data;
		package Structure {
			private import Data::*;
			private import Functions::*;
			part Office : Component;
			part Clerk : Component {
				:>> isActor = true;
				:>> isHuman = true;
			}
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
				view SDFB : Arcadia::SDFB {
					expose 'Capture Movement';
					expose 'Compute Position';
					expose 'Read Button';
					expose 'Run Diagnostics';
					expose 'Optical Data';
					expose 'Button State';
				}
				action 'Capture Movement' : Function {
					out 'FOP 1' [0..*] : ExchangeItem;
				}
				action 'Compute Position' : Function {
					in 'FIP 1' [0..*] : ExchangeItem;
				}
				action 'Read Button' : Function {
					out 'FOP 1' [0..*] : ExchangeItem;
				}
				action 'Run Diagnostics' : Function {
					in 'FIP 1' [0..*] : ExchangeItem;
				}
				flow 'Optical Data' : FunctionalExchange from 'Capture Movement'.'FOP 1' to 'Compute Position'.'FIP 1';
				flow 'Button State' : FunctionalExchange from 'Read Button'.'FOP 1' to 'Run Diagnostics'.'FIP 1';
				action 'diagnostic chain' : FunctionalChain {
					perform action 'Run Diagnostics' references 'Root System Function'.'Run Diagnostics' :> involvedFunctions;
					perform action 'Read Button' references 'Root System Function'.'Read Button' :> involvedFunctions;
					flow :> 'Root System Function'.'Button State', involvedFunctionalExchanges from 'Read Button'.'FOP 1' to 'Run Diagnostics'.'FIP 1';
				}
			}
		}
		package Capabilities {
			private import Functions::*;
			private import Structure::*;
			// [V18.07, V18.10] CAP-06 (pre- and post-condition, deferred) and CAP-09 (available in a mode, written in the system) are not written here
			occurrence 'Move Cursor' : Capability {
				// [V18.15] CAP-02: involved functions, also performed by the chain owned by the capability
				ref action :>> involvedFunctions = ('Root System Function'.'Capture Movement', 'Root System Function'.'Compute Position');
				// [V18.02, V18.03] CAP-04: the system (involved by Capella) and two actors
				ref part :>> involvedComponents = (System, User, Technician);
				// [V18.04] CAP-03: a chain owned by the capability
				action 'read movement' : FunctionalChain {
					perform action 'Compute Position' references 'Root System Function'.'Compute Position' :> involvedFunctions;
					perform action 'Capture Movement' references 'Root System Function'.'Capture Movement' :> involvedFunctions;
					flow :> 'Root System Function'.'Optical Data', involvedFunctionalExchanges from 'Capture Movement'.'FOP 1' to 'Compute Position'.'FIP 1';
				}
				// [V18.16] CAP-03: chains owned elsewhere (by a function, by another capability) are referenced; the owned chain is not
				ref action :>> involvedFunctionalChains = ('Root System Function'.'diagnostic chain', Click.'click chain');
				// [V18.06] CAP-07: two included capabilities
				ref occurrence :>> includedCapabilities = ('Detect Movement', 'Compute Speed');
				// [V18.18] ELEM-09, PV-01: a property value on a capability, written as an attribute of it
				attribute priority : Integer = 2;
				view 'CC Move Cursor' : CC {
					expose 'Detect Movement';
					expose 'Compute Speed';
					expose User;
					expose Technician;
					expose 'Provide Interface to User';
				}
			}
			occurrence Click : Capability {
				ref part :>> involvedComponents = (System, Technician);
				// [V18.05] CAP-03: a second chain on the same exchange, owned by another capability
				action 'click chain' : FunctionalChain {
					perform action 'Run Diagnostics' references 'Root System Function'.'Run Diagnostics' :> involvedFunctions;
					perform action 'Read Button' references 'Root System Function'.'Read Button' :> involvedFunctions;
					flow :> 'Root System Function'.'Button State', involvedFunctionalExchanges from 'Read Button'.'FOP 1' to 'Run Diagnostics'.'FIP 1';
				}
				view 'CC Click' : CC {
					expose 'Double Click';
					expose 'Right Click';
					expose 'Support Maintenance';
					expose Technician;
				}
			}
			occurrence 'Detect Movement' : Capability {
				ref part :>> involvedComponents = (System);
			}
			occurrence 'Compute Speed' : Capability {
				ref part :>> involvedComponents = (System);
			}
			// [V18.08] CAP-10: the extension of Click is not translated
			occurrence 'Double Click' : Capability {
				ref part :>> involvedComponents = (System);
			}
			// [V18.09] CAP-11: the generalization to Click is deferred (OP-REC)
			occurrence 'Right Click' : Capability {
				ref part :>> involvedComponents = (System);
			}
			// [V18.12, V18.01] REAL-01: capabilities created by the transition from OA
			occurrence 'Navigate Documents' : Capability {
				allocation : Realization allocate OA::Capabilities::'Navigate Documents' to self;
				ref occurrence :>> includedCapabilities = ('Read Documents');
			}
			occurrence 'Read Documents' : Capability {
				allocation : Realization allocate OA::Capabilities::'Read Documents' to self;
			}
			// [V18.11] MIG-46: a sub-package of capabilities
			// [V18.20] CAP-01: a sub-package of capability realizations
			package Advanced {
				occurrence Calibrate : Capability {
					ref part :>> involvedComponents = (System);
				}
			}
			view MCB : Arcadia::MCB;
			// [V18.11] MIG-46: the missions and their sub-packages go in Capabilities, as in the example of the mapping
			package 'Other Missions';
			// [V18.13, V18.14] MIS-01, MIS-02 (two exploited capabilities), MIS-03 (the system and two actors)
			occurrence 'Provide Interface to User' : Mission {
				ref occurrence :>> exploitedCapabilities = ('Move Cursor', 'Detect Movement');
				ref part :>> involvedComponents = (System, User, Technician);
				view 'CM Provide Interface' : CM {
					expose 'Move Cursor';
					expose 'Detect Movement';
					expose User;
					expose Technician;
				}
			}
			occurrence 'Support Maintenance' : Mission {
				ref occurrence :>> exploitedCapabilities = (Click);
				ref part :>> involvedComponents = (System);
			}
		}
		package Interfaces;
		package Data;
		package Structure {
			private import Data::*;
			private import Functions::*;
			part System : Component {
				// [V18.10] MS-01: a machine of modes, needed for CAP-09 (no transition)
				#modes exhibit state 'System State Machine' [1] {
					state operating;
					state maintenance;
				}
				// [V18.10] CAP-09, MS-14: a capability available in a mode is allocated to it, in the component
				allocate Capabilities::'Move Cursor' to 'System State Machine'.operating;
				allocate Capabilities::Advanced::Calibrate to 'System State Machine'.operating;
				allocate Capabilities::Advanced::Calibrate to 'System State Machine'.maintenance;
			}
			part User : Component {
				:>> isActor = true;
			}
			part Technician : Component {
				:>> isActor = true;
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
			// [V18.01, V18.12, V18.02] CAP-01, REAL-01: capability realizations created by the transition from SA
			occurrence 'Move Cursor' : Capability {
				allocation : Realization allocate SA::Capabilities::'Move Cursor' to self;
				ref part :>> involvedComponents = ('Logical System');
				ref occurrence :>> includedCapabilities = ('Detect Movement', 'Compute Speed');
			}
			occurrence Click : Capability {
				allocation : Realization allocate SA::Capabilities::Click to self;
				ref part :>> involvedComponents = ('Logical System');
			}
			occurrence 'Detect Movement' : Capability {
				allocation : Realization allocate SA::Capabilities::'Detect Movement' to self;
				ref part :>> involvedComponents = ('Logical System');
			}
			occurrence 'Compute Speed' : Capability {
				allocation : Realization allocate SA::Capabilities::'Compute Speed' to self;
				ref part :>> involvedComponents = ('Logical System');
			}
			package Advanced {
				occurrence Scroll : Capability;
				occurrence Zoom : Capability;
				// [V18.20] VIEW-05: a diagram attached to a capability sub-package, owned by that package
				view '[CRB] Advanced' : CRB {
					expose Zoom;
				}
			}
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
			// [V18.17] CAP-01, REAL-01: capability realizations created by the capability transition LA to PA, with the included
			// capabilities (CAP-07) and the system involved by Capella (CAP-04); pre- and post-conditions deferred (CAP-06)
			occurrence 'Move Cursor' : Capability {
				allocation : Realization allocate LA::Capabilities::'Move Cursor' to self;
				ref part :>> involvedComponents = ('Physical System');
				ref occurrence :>> includedCapabilities = ('Detect Movement', 'Compute Speed');
			}
			occurrence 'Detect Movement' : Capability {
				allocation : Realization allocate LA::Capabilities::'Detect Movement' to self;
				ref part :>> involvedComponents = ('Physical System');
			}
			occurrence 'Compute Speed' : Capability {
				allocation : Realization allocate LA::Capabilities::'Compute Speed' to self;
				ref part :>> involvedComponents = ('Physical System');
			}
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

