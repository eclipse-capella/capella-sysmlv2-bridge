// Copyright (c) 2026 Obeo.
// This program and the accompanying materials are made available under the terms of the
// Eclipse Public License v2.0 which accompanies this distribution, and is available at
// https://www.eclipse.org/legal/epl-2.0/
//
// SPDX-License-Identifier: EPL-2.0

// Expected result of the migration of input/MappingTest-10-FunctionalChain.capella.
// Written by hand from the mapping rules (doc/mapping, integrated version), not generated: each line is justified by a rule ID.
// Scope of this case: section 10 Functional Chain (FC-01 to FC-15).
// A reference has no name in Capella: it is named after the referenced element, with a number when the element is referenced
// several times in the chain (FC Tooling requirements).
occurrence def 'MappingTest-10-FunctionalChain' {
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
				// Parameters generated for the interaction (MIG-10)
				action Detect : Function {
					out 'FOP 1' [0..*] : ExchangeItem;
				}
				action Respond : Function {
					in 'FIP 1' [0..*] : ExchangeItem;
				}
				flow Alarm : FunctionalExchange from Detect.'FOP 1' to Respond.'FIP 1';
				// [V10.02] FC-01: an operational process is a functional chain
				action 'react to alarm' : FunctionalChain {
					perform action Respond references 'Root Operational Activity'.Respond :> involvedFunctions;
					perform action Detect references 'Root Operational Activity'.Detect :> involvedFunctions;
					flow :> 'Root Operational Activity'.Alarm, involvedFunctionalExchanges from Detect.'FOP 1' to Respond.'FIP 1';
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
				action Capture : Function {
					in 'FIP 1' [0..*] : ExchangeItem;
					in 'FIP 2' [0..*] : ExchangeItem;
					out 'FOP 1' [0..*] : ExchangeItem;
					ref item :> 'FOP 1' : 'Raw X' [0..*];
					ref item :> 'FOP 1' : 'Raw Y' [0..*];
					out 'FOP 2' [0..*] : ExchangeItem;
				}
				action Transform : Function {
					in 'FIP 1' [0..*] : ExchangeItem;
					ref item :> 'FIP 1' : 'Raw X' [0..*];
					ref item :> 'FIP 1' : 'Raw Y' [0..*];
					in 'FIP 2' [0..*] : ExchangeItem;
					out 'FOP 1' : 'Motion Vector';
					out 'FOP 2' [0..*] : ExchangeItem;
				}
				action Update : Function {
					in 'FIP 1' : 'Motion Vector';
					out 'FOP 1' [0..*] : ExchangeItem;
					out 'FOP 2' [0..*] : ExchangeItem;
				}
				action Log : Function {
					in 'FIP 1' [0..*] : ExchangeItem;
					in 'FIP 2' [0..*] : ExchangeItem;
					in 'FIP 3' [0..*] : ExchangeItem;
				}
				action Check : Function {
					out 'FOP 1' [0..*] : ExchangeItem;
					out 'FOP 2' [0..*] : ExchangeItem;
				}
				action Pipeline : Function {
					action 'Stage A' : Function {
						out 'FOP 1' [0..*] : ExchangeItem;
					}
					action 'Stage B' : Function {
						in 'FIP 1' [0..*] : ExchangeItem;
					}
					flow Intermediate : FunctionalExchange from 'Stage A'.'FOP 1' to 'Stage B'.'FIP 1';
					// [V10.01] FC-01: a chain owned by a sub-function
					action staged : FunctionalChain {
						perform action 'Stage B' references 'Root Logical Function'.Pipeline.'Stage B' :> involvedFunctions;
						perform action 'Stage A' references 'Root Logical Function'.Pipeline.'Stage A' :> involvedFunctions;
						flow :> 'Root Logical Function'.Pipeline.Intermediate, involvedFunctionalExchanges from 'Stage A'.'FOP 1' to 'Stage B'.'FIP 1';
					}
				}
				flow 'Optical Data' : FunctionalExchange from Capture.'FOP 1' to Transform.'FIP 1' {
					ref item :> payload : 'Raw X' [0..*];
					ref item :> payload : 'Raw Y' [0..*];
				}
				flow 'Motion Data' : FunctionalExchange from Transform.'FOP 1' to Update.'FIP 1' {
					ref item :>> payload : 'Motion Vector' [*];
				}
				flow Sensitivity : FunctionalExchange from Update.'FOP 1' to Capture.'FIP 1';
				flow Report : FunctionalExchange from Update.'FOP 2' to Log.'FIP 1';
				flow Trigger : FunctionalExchange from Check.'FOP 1' to Capture.'FIP 2';
				// [V10.22] MIG-80: isMulticast set on this exchange (residual attribute, not in the user interface): not translated, reported
				flow Probe : FunctionalExchange from Check.'FOP 2' to Transform.'FIP 2';
				flow 'Raw Record' : FunctionalExchange from Capture.'FOP 2' to Log.'FIP 2';
				flow 'Result Record' : FunctionalExchange from Transform.'FOP 2' to Log.'FIP 3';
				// [V10.01, V10.04, V10.05] FC-01, FC-02, FC-03
				action 'read movement' : FunctionalChain {
					perform action Transform references 'Root Logical Function'.Transform :> involvedFunctions;
					perform action Capture references 'Root Logical Function'.Capture :> involvedFunctions;
					flow :> 'Root Logical Function'.'Optical Data', involvedFunctionalExchanges from Capture.'FOP 1' to Transform.'FIP 1';
				}
				action 'move pointer' : FunctionalChain {
					perform action Transform references 'Root Logical Function'.Transform :> involvedFunctions;
					perform action Capture references 'Root Logical Function'.Capture :> involvedFunctions;
					perform action Update references 'Root Logical Function'.Update :> involvedFunctions;
					perform action Log references 'Root Logical Function'.Log :> involvedFunctions;
					// [V10.06, V10.07] FC-13: the link only carries Raw X among the two exchange items of the exchange. FC-08: the exchange
					// context is a Capella text with a link to an element (Ctrl+Space): kept as doc of the link, the link replaced by the name (V10.21, MIG-81, MIG-82)
					flow :> 'Root Logical Function'.'Optical Data', involvedFunctionalExchanges from Capture.'FOP 1' to Transform.'FIP 1' {
						doc /* Exchange context: Raw X is not empty */
						ref item :> payload : 'Raw X' [0..*];
					}
					// [V10.05] FC-13: the exchange declares its exchange item with of: the link repeats it
					flow :> 'Root Logical Function'.'Motion Data', involvedFunctionalExchanges from Transform.'FOP 1' to Update.'FIP 1';
					flow :> 'Root Logical Function'.Report, involvedFunctionalExchanges from Update.'FOP 2' to Log.'FIP 1';
				}
				// [V10.14] A chain named like the function Check, in the same function: no Capella error, a name conflict in SysML v2:
				// renamed (MIG-9, to be decided)
				action 'Check (2)' : FunctionalChain {
					perform action Update references 'Root Logical Function'.Update :> involvedFunctions;
					perform action Transform references 'Root Logical Function'.Transform :> involvedFunctions;
					flow :> 'Root Logical Function'.'Motion Data', involvedFunctionalExchanges from Transform.'FOP 1' to Update.'FIP 1';
				}
				// [V10.03] FC-01: an empty chain is migrated, not skipped
				// [V10.19] Degraded variant (saveable, invalid in Capella: DWF_DF_03, empty chain): migrated, not skipped (MIG-52)
				action 'stop movement' : FunctionalChain;
				// [V10.10, V10.13, V10.20] FC-05: a sequence link (this chain has no exchange or involvement link behind it: DWF_DF_15, DWF_DF_03, MIG-52). FC-06: its pre-condition is not translated (rarely used)
				action 'move and log' : FunctionalChain {
					perform action Update references 'Root Logical Function'.Update :> involvedFunctions;
					perform action Log references 'Root Logical Function'.Log :> involvedFunctions;
					// [V10.21] FC-14: the condition of a sequence link without control node: kept as doc of the succession (MIG-82)
					succession first Update then Log { doc /* Condition: the pointer has moved */ }
				}
				// [V10.08, V10.13] FC-04: a composite chain; a link that starts from a function inside the referenced chain. FC-07: kind
				// COMPOSITE, not translated
				action composite : FunctionalChain {
					perform action 'read movement' references 'Root Logical Function'.'read movement' :> referencedFunctionalChains;
					perform action Update references 'Root Logical Function'.Update :> involvedFunctions;
					flow :> 'Root Logical Function'.'Motion Data', involvedFunctionalExchanges from 'read movement'.Transform.'FOP 1' to Update.'FIP 1';
				}
				// [V10.09] FC-11: two referenced chains joined by the function Transform that belongs to both
				action joined : FunctionalChain {
					perform action 'read movement' references 'Root Logical Function'.'read movement' :> referencedFunctionalChains;
					perform action 'Check (2)' references 'Root Logical Function'.'Check (2)' :> referencedFunctionalChains;
					bind 'read movement'.Transform = 'Check (2)'.Transform;
				}
				// [V10.04] FC-02: a function referenced twice, numbered references
				action 'adjust sensitivity' : FunctionalChain {
					perform action 'Capture 1' references 'Root Logical Function'.Capture :> involvedFunctions;
					perform action Transform references 'Root Logical Function'.Transform :> involvedFunctions;
					perform action Update references 'Root Logical Function'.Update :> involvedFunctions;
					perform action 'Capture 2' references 'Root Logical Function'.Capture :> involvedFunctions;
					flow :> 'Root Logical Function'.'Optical Data', involvedFunctionalExchanges from 'Capture 1'.'FOP 1' to Transform.'FIP 1';
					flow :> 'Root Logical Function'.'Motion Data', involvedFunctionalExchanges from Transform.'FOP 1' to Update.'FIP 1';
					flow :> 'Root Logical Function'.Sensitivity, involvedFunctionalExchanges from Update.'FOP 1' to 'Capture 2'.'FIP 1';
				}
				// [V10.16] FC-04: the same chain referenced twice, numbered references. A sequence link between two chain references
				// is refused by Capella (a sequence link joins functions and control nodes only)
				action twice : FunctionalChain {
					perform action 'read movement 1' references 'Root Logical Function'.'read movement' :> referencedFunctionalChains;
					perform action 'read movement 2' references 'Root Logical Function'.'read movement' :> referencedFunctionalChains;
				}
				// [V10.17] FC-15: the involvement link associated with the sequence link is not translated
				action 'linked sequence' : FunctionalChain {
					perform action Capture references 'Root Logical Function'.Capture :> involvedFunctions;
					perform action Transform references 'Root Logical Function'.Transform :> involvedFunctions;
					flow :> 'Root Logical Function'.'Optical Data', involvedFunctionalExchanges from Capture.'FOP 1' to Transform.'FIP 1';
					succession first Capture then Transform;
				}
				// [V10.11] FC-12 OR, FC-14: the conditions are Capella texts: kept as doc of the node (MIG-82). The control
				// node has no name in Capella: named after its kind (MIG-17, to be decided)
				action 'handle movement' : FunctionalChain {
					perform action Capture references 'Root Logical Function'.Capture :> involvedFunctions;
					perform action Check references 'Root Logical Function'.Check :> involvedFunctions;
					perform action Transform references 'Root Logical Function'.Transform :> involvedFunctions;
					flow :> 'Root Logical Function'.Trigger, involvedFunctionalExchanges from Check.'FOP 1' to Capture.'FIP 2';
					flow :> 'Root Logical Function'.Probe, involvedFunctionalExchanges from Check.'FOP 2' to Transform.'FIP 2';
					succession first Check then 'OR 1';
					decide 'OR 1' { doc /* Conditions: Capture: pointer is moving and Raw X is above threshold; Transform: pointer is not moving */ }
						then Capture;
						then Transform;
				}
				// [V10.11] FC-12 AND: one node that splits, one that joins
				action 'check and capture' : FunctionalChain {
					perform action Capture references 'Root Logical Function'.Capture :> involvedFunctions;
					perform action Check references 'Root Logical Function'.Check :> involvedFunctions;
					perform action Transform references 'Root Logical Function'.Transform :> involvedFunctions;
					perform action Log references 'Root Logical Function'.Log :> involvedFunctions;
					flow :> 'Root Logical Function'.Trigger, involvedFunctionalExchanges from Check.'FOP 1' to Capture.'FIP 2';
					flow :> 'Root Logical Function'.Probe, involvedFunctionalExchanges from Check.'FOP 2' to Transform.'FIP 2';
					flow :> 'Root Logical Function'.'Raw Record', involvedFunctionalExchanges from Capture.'FOP 2' to Log.'FIP 2';
					flow :> 'Root Logical Function'.'Result Record', involvedFunctionalExchanges from Transform.'FOP 2' to Log.'FIP 3';
					succession first Check then 'AND 1';
					fork 'AND 1' { doc /* Conditions: Capture: capture is armed; Transform: transform is armed */ }
						then Capture;
						then Transform;
					succession first Capture then 'AND 2';
					succession first Transform then 'AND 2';
					join 'AND 2';
					succession first 'AND 2' then Log;
				}
				// [V10.11, V10.12] FC-03, FC-12 ITERATE (choice C, PM-17): a pair of ITERATE nodes, entry (merge) and exit (decide), and a back link: no loop action,
				// the functions stay directly reachable by the links. The control nodes have no name in Capella: named after their kind (MIG-17)
				action 'capture repeatedly' : FunctionalChain {
					perform action Capture references 'Root Logical Function'.Capture :> involvedFunctions;
					perform action Check references 'Root Logical Function'.Check :> involvedFunctions;
					perform action Transform references 'Root Logical Function'.Transform :> involvedFunctions;
					perform action Update references 'Root Logical Function'.Update :> involvedFunctions;
					perform action Log references 'Root Logical Function'.Log :> involvedFunctions;
					flow :> 'Root Logical Function'.Trigger, involvedFunctionalExchanges from Check.'FOP 1' to Capture.'FIP 2';
					flow :> 'Root Logical Function'.'Optical Data', involvedFunctionalExchanges from Capture.'FOP 1' to Transform.'FIP 1';
					flow :> 'Root Logical Function'.'Motion Data', involvedFunctionalExchanges from Transform.'FOP 1' to Update.'FIP 1';
					flow :> 'Root Logical Function'.Report, involvedFunctionalExchanges from Update.'FOP 2' to Log.'FIP 1';
					succession first Capture then 'ITERATE 1';
					merge 'ITERATE 1';
					succession first 'ITERATE 1' then Transform;
					succession first Update then 'ITERATE 2';
					decide 'ITERATE 2';
						then Log;
						then 'ITERATE 1';
					succession first Check then Capture;
					succession first Transform then Update;
				}
				// [V10.15] FC-12 OR that merges two paths (several incoming sequence links, one outgoing)
				action 'merge paths' : FunctionalChain {
					perform action Log references 'Root Logical Function'.Log :> involvedFunctions;
					perform action Capture references 'Root Logical Function'.Capture :> involvedFunctions;
					perform action Transform references 'Root Logical Function'.Transform :> involvedFunctions;
					flow :> 'Root Logical Function'.'Raw Record', involvedFunctionalExchanges from Capture.'FOP 2' to Log.'FIP 2';
					flow :> 'Root Logical Function'.'Result Record', involvedFunctionalExchanges from Transform.'FOP 2' to Log.'FIP 3';
					succession first Capture then 'OR 1';
					succession first Transform then 'OR 1';
					merge 'OR 1';
					succession first 'OR 1' then Log;
				}
				// [V10.15] FC-12: nested control nodes, an OR after an AND
				action nested : FunctionalChain {
					perform action Capture references 'Root Logical Function'.Capture :> involvedFunctions;
					perform action Check references 'Root Logical Function'.Check :> involvedFunctions;
					perform action Transform references 'Root Logical Function'.Transform :> involvedFunctions;
					perform action Log references 'Root Logical Function'.Log :> involvedFunctions;
					flow :> 'Root Logical Function'.Trigger, involvedFunctionalExchanges from Check.'FOP 1' to Capture.'FIP 2';
					flow :> 'Root Logical Function'.Probe, involvedFunctionalExchanges from Check.'FOP 2' to Transform.'FIP 2';
					flow :> 'Root Logical Function'.'Optical Data', involvedFunctionalExchanges from Capture.'FOP 1' to Transform.'FIP 1';
					flow :> 'Root Logical Function'.'Raw Record', involvedFunctionalExchanges from Capture.'FOP 2' to Log.'FIP 2';
					succession first Check then 'AND 1';
					fork 'AND 1' { doc /* Conditions: Capture: capture is requested; Transform: transform is requested */ }
						then Capture;
						then Transform;
					succession first Capture then 'OR 1';
					decide 'OR 1' { doc /* Conditions: Transform: data is kept; Log: data is logged */ }
						then Transform;
						then Log;
				}
			}
		}
		package Capabilities {
			private import Functions::*;
			private import Structure::*;
		}
		package Interfaces {
			item def 'Raw X' :> ExchangeItem;
			item def 'Raw Y' :> ExchangeItem;
			item def 'Motion Vector' :> ExchangeItem;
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
				// [V10.18] Created by the Capella LA-to-PA transition of the chain 'read movement' (functions, exchanges and chain).
				// The exchange items were not transitioned: the PA ports keep those of the LA (qualified names)
				action Capture : Function {
					allocation : Realization allocate LA::Functions::'Root Logical Function'.Capture to self;
					in 'FIP 1' [0..*] : ExchangeItem;
					out 'FOP 1' [0..*] : ExchangeItem;
					ref item :> 'FOP 1' : LA::Interfaces::'Raw X' [0..*];
					ref item :> 'FOP 1' : LA::Interfaces::'Raw Y' [0..*];
				}
				action Transform : Function {
					allocation : Realization allocate LA::Functions::'Root Logical Function'.Transform to self;
					in 'FIP 1' [0..*] : ExchangeItem;
					ref item :> 'FIP 1' : LA::Interfaces::'Raw X' [0..*];
					ref item :> 'FIP 1' : LA::Interfaces::'Raw Y' [0..*];
					out 'FOP 1' : LA::Interfaces::'Motion Vector';
				}
				action Update : Function {
					allocation : Realization allocate LA::Functions::'Root Logical Function'.Update to self;
					in 'FIP 1' : LA::Interfaces::'Motion Vector';
					out 'FOP 1' [0..*] : ExchangeItem;
				}
				flow 'Optical Data' : FunctionalExchange from Capture.'FOP 1' to Transform.'FIP 1' {
					allocation : Realization allocate LA::Functions::'Root Logical Function'.'Optical Data' to self;
					ref item :> payload : LA::Interfaces::'Raw X' [0..*];
					ref item :> payload : LA::Interfaces::'Raw Y' [0..*];
				}
				flow 'Motion Data' : FunctionalExchange from Transform.'FOP 1' to Update.'FIP 1' {
					allocation : Realization allocate LA::Functions::'Root Logical Function'.'Motion Data' to self;
					ref item :>> payload : LA::Interfaces::'Motion Vector' [*];
				}
				flow Sensitivity : FunctionalExchange from Update.'FOP 1' to Capture.'FIP 1' {
					allocation : Realization allocate LA::Functions::'Root Logical Function'.Sensitivity to self;
				}
				// [V10.18] FC-01 in the Physical Architecture; REAL-01: the chain realizes the LA chain (fa::FunctionalChainRealization)
				action 'read movement' : FunctionalChain {
					allocation : Realization allocate LA::Functions::'Root Logical Function'.'read movement' to self;
					perform action Transform references 'Root Physical Function'.Transform :> involvedFunctions;
					perform action Capture references 'Root Physical Function'.Capture :> involvedFunctions;
					flow :> 'Root Physical Function'.'Optical Data', involvedFunctionalExchanges from Capture.'FOP 1' to Transform.'FIP 1';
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
