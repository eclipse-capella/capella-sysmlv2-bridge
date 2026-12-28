// Copyright (c) 2026 Obeo.
// This program and the accompanying materials are made available under the terms of the
// Eclipse Public License v2.0 which accompanies this distribution, and is available at
// https://www.eclipse.org/legal/epl-2.0/
//
// SPDX-License-Identifier: EPL-2.0

// Expected result of the migration of input/MappingTest-26-Scenario.capella.
// Written by hand from the mapping rules (doc/mapping, integrated version, and the draft section 26 Scenario SC-01 to SC-37), not generated:
// each line is justified by a rule ID. The unwritten elements (SC-13, SC-22 to SC-28, SC-30 to SC-37) are listed in comments where they occur.
// Scope of this case (state of 2026-12-10): ES, IS and FS scenarios of the Logical Architecture, an OES, an OAS, an ES of the System Analysis and the realizations
// between them (OES <- ES SA <- ES LA). Also built: an ES of the Physical Architecture and the Physical realization, a shared data line, a cancel timer, a mode of an entity on an OES lifeline. Still to build: the EPBS perspective (SC-31 Deferred).
// Order of the time axis (SC-09): the order of the fragments of the scenario in the Capella model (ownedInteractionFragments).
// Lifelines have the name of their component or function (MIG-9: homonyms to test). A scenario keeps its Capella name, with its prefix.
occurrence def 'MappingTest-26-Scenario' {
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
				// [V26.20] FE-01: two operational activities and the interaction between them (an exchange without item)
				action 'Launch Departure' : Function {
					in 'FIP 1' [0..*] : ExchangeItem;
				}
				action 'Prepare Departure' : Function {
					out 'FOP 1' [0..*] : ExchangeItem;
				}
				flow 'Departure Order' : FunctionalExchange from 'Prepare Departure'.'FOP 1' to 'Launch Departure'.'FIP 1';
				// VIEW-01: the diagram [OAIB] is owned by the activity it was created on; VIEW-06: it exposes the 3 elements it displays
				view '[OAIB] Depart' : OAIB {
					expose 'Departure Order';
					expose 'Launch Departure';
					expose 'Prepare Departure';
				}
			}
		}
		package Capabilities {
			private import Functions::*;
			private import Structure::*;
			// [V26.20] CAP-01, CAP-02, CAP-04: an operational capability that involves the two activities and the two entities (created by Capella)
			occurrence 'Depart Train' : Capability {
				ref action :>> involvedFunctions = ('Root Operational Activity'.'Prepare Departure', 'Root Operational Activity'.'Launch Departure');
				ref part :>> involvedComponents = (Operator, Station);
			
				// [V26.20, V26.04] SC-30: a lifeline of a role (Role 1, an operational role) is not written, and no message could be attached to it (roles are not translated). SC-01: an OES (entity scenario); SC-32: its kind (INTERACTION) is not written. SC-02: one lifeline for each entity
				action '[OES] Depart' : Scenario {
					ref part Operator :> Structure::Operator {
						// [V26.25] SC-15: the mode Ready of the entity, displayed on its lifeline after the activity of the station (a state fragment)
						exhibit state Ready references 'Operator Modes'.Ready;
						// SC-08: the events of the second call and of its return (the first call has no return: no event)
						event occurrence 'Departure Order 2 sent';
						event occurrence 'Departure Order 2 return received';
					}
					ref part Station :> Structure::Station {
						// SC-04: the operational activity Launch Departure displayed on the lifeline of the entity, after the return (a state fragment)
						perform action :>> 'Launch Departure';
						event occurrence 'Departure Order 2 received';
						event occurrence 'Departure Order 2 return sent';
					}
					// [V26.20, V26.29] SC-02: the lifelines of a sub-entity of the station (one level) and of a sub-entity of that sub-entity (two levels): the component is designated through its parents, as in the LA (MIG-9: the name of the first segment is not the name of the lifeline)
					ref part Platform :> Station.Platform;
					ref part 'Rail Gate' :> Station.Platform.'Rail Gate';
					// SC-05: a message that carries a functional exchange (an interaction): a call, then a call with its return (SC-08)
					flow 'Departure Order' :> 'Root Operational Activity'.'Departure Order' from Operator.'Prepare Departure'.'FOP 1' to Station.'Launch Departure'.'FIP 1';
					flow 'Departure Order 2' :> 'Root Operational Activity'.'Departure Order' from Operator.'Prepare Departure'.'FOP 1' to Station.'Launch Departure'.'FIP 1';
					message 'Departure Order 2 return' from Station.'Departure Order 2 return sent' to Operator.'Departure Order 2 return received';
					// [V26.14] SC-09: one total order
					succession first 'Departure Order' then 'Departure Order 2';
					succession first 'Departure Order 2' then 'Departure Order 2 return';
					succession first 'Departure Order 2 return' then Station.'Launch Departure';
					// SC-15: the mode Ready is the last element of the time axis: displayed on the lifeline, without a position in time (reported)
					view '[OES] Depart' : OES {
						expose Operator;
						expose Station;
						expose Platform;
						expose 'Rail Gate';
					}
				}
			
				// [V26.21] SC-01: an OAS (activity scenario); SC-03: one lifeline for each operational activity, with the events of the second call and of its return
				action '[OAS] Depart activities' : Scenario {
					perform action 'Prepare Departure' references 'Root Operational Activity'.'Prepare Departure' {
						event occurrence 'Departure Order 2 sent';
						event occurrence 'Departure Order 2 return received';
					}
					perform action 'Launch Departure' references 'Root Operational Activity'.'Launch Departure' {
						event occurrence 'Departure Order 2 received';
						event occurrence 'Departure Order 2 return sent';
					}
					flow 'Departure Order' :> 'Root Operational Activity'.'Departure Order' from 'Prepare Departure'.'FOP 1' to 'Launch Departure'.'FIP 1';
					flow 'Departure Order 2' :> 'Root Operational Activity'.'Departure Order' from 'Prepare Departure'.'FOP 1' to 'Launch Departure'.'FIP 1';
					message 'Departure Order 2 return' from 'Launch Departure'.'Departure Order 2 return sent' to 'Prepare Departure'.'Departure Order 2 return received';
					succession first 'Departure Order' then 'Departure Order 2';
					succession first 'Departure Order 2' then 'Departure Order 2 return';
					view '[OAS] Depart activities' : OAS {
						expose 'Prepare Departure';
						expose 'Launch Departure';
					}
				}
			}
		}
		package Interfaces;
		package Data;
		package Structure {
			private import Data::*;
			private import Functions::*;
			// [V26.20] COMP-02, COMP-03, COMP-08: an operational actor (human) that performs the activity Prepare Departure, and an operational entity that performs Launch Departure
			part Operator : Component {
				:>> isActor = true;
				:>> isHuman = true;
				perform 'Root Operational Activity'.'Prepare Departure';
				// [V26.25] MS-01, MS-02: a machine of modes of the operational actor, with one mode. MIG-63: no initial pseudo-state, so no entry
				#modes exhibit state 'Operator Modes' [1] {
					state Ready;
				}
			}
			part Station : Component {
				perform 'Root Operational Activity'.'Launch Departure';
				// [V26.29] COMP-09: sub-entities of the station, on two levels (used by lifelines of the OES)
				part Platform : Component {
					part 'Rail Gate' : Component;
				}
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
			}
		}
		package Capabilities {
			private import Functions::*;
			private import Structure::*;
			// [V26.22] CAP-01, CAP-04: a system capability that involves the system (created by Capella)
			occurrence 'System Capability' : Capability {
				ref part :>> involvedComponents = (System);
				// [V26.22] SC-01, CAP-08: an ES owned by the capability; SC-17: it realizes the operational scenario [OES] Depart (REAL-01). SC-32: its kind (DATA_FLOW) is not written. No lifeline, no message, hence no view content
				action '[ES] System read movement' : Scenario {
					allocation : Realization allocate OA::Capabilities::'Depart Train'.'[OES] Depart' to self;
				}
			}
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
				action 'Transform Data' : Function {
					in 'FIP 1' [0..*] : ExchangeItem;
					out 'FOP 1' [0..*] : ExchangeItem;
					out 'FOP 2' [0..*] : ExchangeItem;
					out 'FOP 3' [0..*] : ExchangeItem;
				}
				action 'Update Pointer' : Function {
					in 'FIP 1' [0..*] : ExchangeItem;
					out 'FOP 1' [0..*] : ExchangeItem;
				}
				action 'Move Mouse' : Function {
					out 'FOP 1' [0..*] : ExchangeItem;
				}
				action 'Watch Pointer' : Function {
					in 'FIP 1' [0..*] : ExchangeItem;
				}
				action 'Capture Movement' : Function {
					in 'FIP 1' [0..*] : ExchangeItem;
					in 'FIP 2' [0..*] : ExchangeItem;
					out 'FOP 1' [0..*] : ExchangeItem;
				}
				action 'Light Surface' : Function {
					in 'FIP 1' [0..*] : ExchangeItem;
				}
				// FE-01: seven functional exchanges that carry no exchange item. 'Optical Data' and 'Optical Quality' join the same two ports
				flow Motion : FunctionalExchange from 'Move Mouse'.'FOP 1' to 'Capture Movement'.'FIP 1';
				flow 'Optical Data' : FunctionalExchange from 'Capture Movement'.'FOP 1' to 'Transform Data'.'FIP 1';
				flow 'Motion Vector' : FunctionalExchange from 'Transform Data'.'FOP 1' to 'Update Pointer'.'FIP 1';
				flow 'Pointer Position' : FunctionalExchange from 'Update Pointer'.'FOP 1' to 'Watch Pointer'.'FIP 1';
				// [V26.09] FE-02, FE-07: an exchange that carries one exchange item (an operation): payload redefined, mechanism stated
				flow 'Sensor Command' : FunctionalExchange, OperationMechanism from 'Transform Data'.'FOP 2' to 'Capture Movement'.'FIP 2' {
					ref item :>> payload : 'Sensor Order' [*];
				}
				flow 'Light Command' : FunctionalExchange from 'Transform Data'.'FOP 3' to 'Light Surface'.'FIP 1';
				// [V26.09] FE-06: an exchange that carries two exchange items; their mechanisms differ, so none is written (EI-02)
				flow 'Optical Quality' : FunctionalExchange from 'Capture Movement'.'FOP 1' to 'Transform Data'.'FIP 1' {
					ref item :> payload : 'Sensor Status' [0..*];
					ref item :> payload : 'Shared Config' [0..*];
				}
			}
		}

		package Capabilities {
			private import Functions::*;
			private import Structure::*;
			// [V26.01] CAP-01, CAP-04, CAP-08: a capability that owns one scenario of each of the kinds ES, FS, IS, with the components it involves
			occurrence 'Track Movement' : Capability {
				ref part :>> involvedComponents = (User, 'Logical System'.'Sensor Unit', 'Logical System'.Controller);

				// [V26.03, V26.06, V26.07] SC-01: an ES (kind DATA_FLOW), owned by its capability (CAP-08). SC-32: its kind is not written
				// SC-37: the order of the lifelines is not written (layout)
				action '[ES] Read movement' : Scenario {
					// [V26.31] SC-27: pre-condition « Sensor powered » and post-condition « Movement stored » (constraints owned by the scenario): not translated (rarely used), reported
					// SC-17: the scenario of the logical architecture realizes the scenario of the system analysis (REAL-01)
					allocation : Realization allocate SA::Capabilities::'System Capability'.'[ES] System read movement' to self;
					// [V26.03] SC-02: a lifeline of an actor and a lifeline of a component. The actor is reached through the package: its lifeline has the same name
					ref part User :> Structure::User;
					ref part 'Sensor Unit' :> 'Logical System'.'Sensor Unit' {
						// [V26.10] SC-04: the function is allocated to a sub-component (P3): it is placed through that sub-component; a second execution of it
						part :>> Optics {
							perform action :>> 'Capture Movement';
							perform action 'Capture Movement 2' :> 'Capture Movement', 'Sensor Unit'.Healthy.timeEnclosedOccurrences;
						}
						// [V26.19] SC-15: a state of the machine of the component (Healthy), written on the component that owns it
						exhibit state Healthy references 'Sensor States'.Healthy;
						// SC-08: the events of the call 'Sensor Command 3' and of its return
						event occurrence 'Sensor Command 3 received';
						event occurrence 'Sensor Command 3 return sent';
					}
					ref part Controller :> 'Logical System'.Controller {
						// [V26.19] SC-15: a mode of the component
						exhibit state Tracking references 'Controller Modes'.Tracking;
						event occurrence 'Sensor Command 3 sent';
						event occurrence 'Sensor Command 3 return received';
					}

					// [V26.06, V26.08] SC-05: messages that carry a functional exchange: a flow that specializes the exchange, between function ports reached
					// through the lifelines (a function of a sub-component is reached through it). The same exchange used again is numbered
					flow Motion :> 'Root Logical Function'.Motion from User.'Move Mouse'.'FOP 1' to 'Sensor Unit'.Optics.'Capture Movement'.'FIP 1';
					flow 'Optical Data' :> 'Root Logical Function'.'Optical Data' from 'Sensor Unit'.Optics.'Capture Movement'.'FOP 1' to Controller.'Transform Data'.'FIP 1';
					flow 'Optical Quality' :> 'Root Logical Function'.'Optical Quality' from 'Sensor Unit'.Optics.'Capture Movement'.'FOP 1' to Controller.'Transform Data'.'FIP 1';
					flow 'Optical Data 2' :> 'Root Logical Function'.'Optical Data' from 'Sensor Unit'.Optics.'Capture Movement'.'FOP 1' to Controller.'Transform Data'.'FIP 1';
					flow 'Sensor Command' :> 'Root Logical Function'.'Sensor Command' from Controller.'Transform Data'.'FOP 2' to 'Sensor Unit'.Optics.'Capture Movement'.'FIP 2';
					flow 'Light Command' :> 'Root Logical Function'.'Light Command' from Controller.'Transform Data'.'FOP 3' to 'Sensor Unit'.'Light Surface'.'FIP 1';
					flow 'Optical Data 3' :> 'Root Logical Function'.'Optical Data' from 'Sensor Unit'.Optics.'Capture Movement'.'FOP 1' to Controller.'Transform Data'.'FIP 1';
					flow 'Motion 2' :> 'Root Logical Function'.Motion from User.'Move Mouse'.'FOP 1' to 'Sensor Unit'.Optics.'Capture Movement'.'FIP 1';
					flow 'Sensor Command 2' :> 'Root Logical Function'.'Sensor Command' from Controller.'Transform Data'.'FOP 2' to 'Sensor Unit'.Optics.'Capture Movement'.'FIP 2';
					flow 'Optical Quality 2' :> 'Root Logical Function'.'Optical Quality' from 'Sensor Unit'.Optics.'Capture Movement'.'FOP 1' to Controller.'Transform Data'.'FIP 1';
					// [V26.17] SC-13: the CRITICAL fragment is not written, its content stays in the sequence
					flow 'Optical Data 4' :> 'Root Logical Function'.'Optical Data' from 'Sensor Unit'.Optics.'Capture Movement'.'FOP 1' to Controller.'Transform Data'.'FIP 1';
					// [V26.13] SC-22: a synchronous call is written as the other messages; SC-08: its return is a second message, in the reverse direction
					flow 'Sensor Command 3' :> 'Root Logical Function'.'Sensor Command' from Controller.'Transform Data'.'FOP 2' to 'Sensor Unit'.Optics.'Capture Movement'.'FIP 2';
					// [V26.09] SC-08: the return carries the exchange item of the call
					message 'Sensor Command 3 return' of Interfaces::'Sensor Order' from 'Sensor Unit'.'Sensor Command 3 return sent' to Controller.'Sensor Command 3 return received';
					// [V26.17, V26.22] SC-13: the ASSERT fragment is not written, its content stays. SC-19, MIG-82: the exchange context is a free text: kept as doc
					flow 'Optical Data 5' :> 'Root Logical Function'.'Optical Data' from 'Sensor Unit'.Optics.'Capture Movement'.'FOP 1' to Controller.'Transform Data'.'FIP 1' { doc /* Exchange context: quality > 80 */ }
					// [V26.17] SC-13: the STRICT fragment is not written, its content stays
					// [V26.09] SC-20: the message is concerned with one of the two exchange items of its exchange
					flow 'Optical Quality 3' :> 'Root Logical Function'.'Optical Quality' from 'Sensor Unit'.Optics.'Capture Movement'.'FOP 1' to Controller.'Transform Data'.'FIP 1' {
						ref item :> payload : Interfaces::'Sensor Status' [0..*];
					}

					// [V26.14] SC-09: one total order, one succession from each element of the time axis to the next one
					succession first Motion then 'Optical Data';
					succession first 'Optical Data' then 'Optical Quality';
					succession first 'Optical Quality' then 'Optical Data 2';
					succession first 'Optical Data 2' then 'Sensor Unit'.Optics.'Capture Movement';
					// SC-15: the mode Tracking is not in the chain of successions: the element that follows it (the LOOP) happens during it
					succession first 'Sensor Unit'.Optics.'Capture Movement' then 'LOOP 1';
					// [V26.16] SC-11: a LOOP fragment: an entry merge, an exit decide and a back succession. Its guard is a free text ('while moving'): kept as doc of the node (SC-12, MIG-82)
					merge 'LOOP 1' :> Controller.Tracking.timeEnclosedOccurrences { doc /* Guards: while moving */ }
						then 'Sensor Command';
					succession first 'Sensor Command' then 'LOOP 1 end';
					decide 'LOOP 1 end';
						then 'LOOP 1';
						then 'ALT 1';
					// [V26.15] SC-10: an ALT fragment with two operands. The guard of the first one is a free text ('light level is low'): kept as doc of the node, with the text of the second one, 'else' (SC-12, MIG-82)
					decide 'ALT 1' { doc /* Guards: light level is low; else */ }
						then 'Light Command';
						else 'Optical Data 3';
					succession first 'Light Command' then 'ALT 1 end';
					succession first 'Optical Data 3' then 'ALT 1 end';
					merge 'ALT 1 end';
						then 'PAR 1';
					// [V26.16] SC-11: a PAR fragment with two operands
					fork 'PAR 1';
						then 'Motion 2';
						then 'Sensor Command 2';
					succession first 'Motion 2' then 'PAR 1 end';
					succession first 'Sensor Command 2' then 'PAR 1 end';
					join 'PAR 1 end';
						then 'OPT 1';
					// [V26.15] SC-10: an OPT fragment: one succession goes straight to the merge. The NEG fragment that follows is not written (SC-13)
					decide 'OPT 1';
						then 'Optical Quality 2';
						then 'OPT 1 end';
					succession first 'Optical Quality 2' then 'OPT 1 end';
					merge 'OPT 1 end';
						then 'Optical Data 4';
					// SC-24: the arming of the timer is deferred (OP-CONSTRAINTS); SC-25: the found message is not translated; SC-26: the duration is deferred
					// SC-15: the state Healthy is not in the chain: the function that follows it happens during it
					succession first 'Optical Data 4' then 'Sensor Unit'.Optics.'Capture Movement 2';
					// [V26.18] SC-14: a reference to a scenario of another capability
					perform action '[ES] Check sensor' references 'Maintain Sensor'.'[ES] Check sensor';
					succession first 'Sensor Unit'.Optics.'Capture Movement 2' then '[ES] Check sensor';
					succession first '[ES] Check sensor' then 'Sensor Command 3';
					succession first 'Sensor Command 3' then 'Sensor Command 3 return';
					// SC-25: the lost message 'Pointer Position' is not translated. SC-13: the ASSERT, STRICT, SEQ, IGNORE, CONSIDER and UNSET fragments are not written
					succession first 'Sensor Command 3 return' then 'Optical Data 5';
					succession first 'Optical Data 5' then 'Optical Quality 3';

					// SC-21: the diagram of the scenario
					view '[ES] Read movement' : ES {
						expose User;
						expose 'Sensor Unit';
						expose Controller;
					}
				}
				// [V26.02] SC-01: empty scenarios (kind not written, SC-32). A scenario named like a scenario of another capability, like its own capability, or like a SysML v2 reserved word (MIG-16: written between quotes)
				action '[ES] Check sensor' : Scenario;
				action 'Track Movement' : Scenario;
				action 'first' : Scenario;
				// [V26.28] SC-01, SC-33: a merged scenario; the attribute merged is not translated (trace of a transition tool), the scenario is written like an empty one
				action 'Merged scenario' : Scenario;
				// [V26.02] SC-01, MIG-66: two scenarios of the same capability with the same name (Capella accepts it): the second one is renamed with a numbered suffix, as for homonymous functions (MIG-4)
				action 'Twin scenario' : Scenario;
				action 'Twin scenario (2)' : Scenario;
				// [V26.02] SC-01: names that are features of every action (done, start): not reserved words, the pilot accepts them as the name of a scenario owned by a capability
				action done : Scenario;
				action start : Scenario;
			}

			occurrence 'Maintain Sensor' : Capability {
				// CAP-02: the functions involved by the capability (Capella involves them for the functions that appear in its scenarios); CAP-04: its components
				ref action :>> involvedFunctions = ('Root Logical Function'.'Capture Movement', 'Root Logical Function'.'Transform Data', 'Root Logical Function'.'Update Pointer');
				ref part :>> involvedComponents = ('Logical System'.'Sensor Unit', 'Logical System'.Controller, User);

				// [V26.12, V26.13, V26.21] SC-18: this ES realizes the functional scenario [FS] Read movement functions of the same perspective: a trace of the transition tool, not written. SC-07: messages that carry a component exchange: an interface usage that specializes the exchange, between the ports reached
				// through the lifelines. Two exchanges between the same ports, then the same exchange again (numbered)
				action '[ES] Check sensor' : Scenario {
					ref part 'Sensor Unit' :> 'Logical System'.'Sensor Unit' {
						event occurrence 'Cable 2 return received';
					}
					ref part Controller :> 'Logical System'.Controller {
						event occurrence 'Cable 2 return sent';
					}
					// [V26.33] SC-07, SC-20: a message that states an exchange item owns a flow named as the feature of the port
					interface Cable :> 'Logical System'.Cable connect 'Sensor Unit'.'CP 2' to Controller.'CP 1' {
						flow sensorStatus of Interfaces::'Sensor Status' from cp1.sensorStatus to cp2.sensorStatus;
					}
					interface 'Debug Cable' :> 'Logical System'.'Debug Cable' connect 'Sensor Unit'.'CP 2' to Controller.'CP 1' {
						flow sensorStatus of Interfaces::'Sensor Status' from cp1.sensorStatus to cp2.sensorStatus;
					}
					// [V26.12] SC-07: a message without stated exchange item has no flow
					interface 'Cable 2' :> 'Logical System'.Cable connect 'Sensor Unit'.'CP 2' to Controller.'CP 1';
					// SC-08: the return of the call
					message 'Cable 2 return' from Controller.'Cable 2 return sent' to 'Sensor Unit'.'Cable 2 return received';
					// SC-09: the order is written on the flow of a message that states an item (flow then flow, flow then interface usage)
					succession first Cable.sensorStatus then 'Debug Cable'.sensorStatus;
					succession first 'Debug Cable'.sensorStatus then 'Cable 2';
					succession first 'Cable 2' then 'Cable 2 return';
					view '[ES] Check sensor' : ES {
						expose 'Sensor Unit';
						expose Controller;
					}
				}

				// [V26.11, V26.13] An IS (kind INTERFACE): messages that carry an exchange item of an interface
				action '[IS] Order sensor' : Scenario {
					ref part 'Sensor Unit' :> 'Logical System'.'Sensor Unit' {
						event occurrence 'Sensor Order sent';
						event occurrence 'Sensor Order return received';
						event occurrence 'Sensor Status sent';
						event occurrence 'Sensor Order 2 sent';
					}
					ref part Controller :> 'Logical System'.Controller {
						event occurrence 'Sensor Order received';
						event occurrence 'Sensor Order return sent';
						event occurrence 'Sensor Status received';
						event occurrence 'Sensor Order 2 received';
					}
					// SC-02: a lifeline that carries no message once the creation and the destruction messages (SC-23) are not written
					ref part User :> Structure::User;
					// SC-06: a message of an exchange item, with its two events. SC-22: synchronous or asynchronous is not written. SC-35: the interface is not written
					message 'Sensor Order' of Interfaces::'Sensor Order' from 'Sensor Unit'.'Sensor Order sent' to Controller.'Sensor Order received';
					// SC-08: the return, with the exchange item of the call
					message 'Sensor Order return' of Interfaces::'Sensor Order' from Controller.'Sensor Order return sent' to 'Sensor Unit'.'Sensor Order return received';
					message 'Sensor Status' of Interfaces::'Sensor Status' from 'Sensor Unit'.'Sensor Status sent' to Controller.'Sensor Status received';
					// SC-35: the same exchange item through another interface (Sensor Maintenance) gives the same message
					message 'Sensor Order 2' of Interfaces::'Sensor Order' from 'Sensor Unit'.'Sensor Order 2 sent' to Controller.'Sensor Order 2 received';
					succession first 'Sensor Order' then 'Sensor Order return';
					succession first 'Sensor Order return' then 'Sensor Status';
					succession first 'Sensor Status' then 'Sensor Order 2';
					view '[IS] Order sensor' : IS {
						expose 'Sensor Unit';
						expose Controller;
						expose User;
					}
				}

				// [V26.05, V26.20] An FS (kind FUNCTIONAL): lifelines of functions, messages that carry a functional exchange, a mode
				action '[FS] Read movement functions' : Scenario {
					// SC-03: a lifeline of a function is a reference to the function
					perform action 'Capture Movement' references 'Root Logical Function'.'Capture Movement';
					perform action 'Transform Data' references 'Root Logical Function'.'Transform Data';
					perform action 'Update Pointer' references 'Root Logical Function'.'Update Pointer';
					// SC-16: a mode shown on the lifeline of a function is written on the component that owns the mode, added to the scenario
					ref part Controller :> 'Logical System'.Controller {
						exhibit state Tracking references 'Controller Modes'.Tracking;
					}
					flow 'Optical Data' :> 'Root Logical Function'.'Optical Data' from 'Capture Movement'.'FOP 1' to 'Transform Data'.'FIP 1';
					flow 'Motion Vector' :> 'Root Logical Function'.'Motion Vector' from 'Transform Data'.'FOP 1' to 'Update Pointer'.'FIP 1';
					succession first 'Optical Data' then 'Motion Vector';
					// SC-16: the mode Tracking is the last element of the time axis: no position in time (reported)
					view '[FS] Read movement functions' : FS {
						expose 'Capture Movement';
						expose 'Transform Data';
						expose 'Update Pointer';
					}
				}
			}
		}

		package Interfaces {
			// EI-01: the exchange items of the interfaces. The exchange mechanism (OPERATION, EVENT) of an item that no exchange conveys is not written (EI-02)
			item def 'Sensor Order' :> ExchangeItem;
			item def 'Sensor Status' :> ExchangeItem;
			// [V26.24, V26.26] EI-01: an item with the mechanism SHARED_DATA, displayed in the IS as a lifeline of shared data (SC-29: Deferred, OP-SC-SHARED-DATA): the lifeline is not written, the item is (EI-02: its mechanism is not written)
			item def 'Shared Config' :> ExchangeItem;
			// IF-01, IF-02: two interfaces that share the item Sensor Order (N1), and the interface that Capella created for the creation message (IF-05, IF-06 not translated)
			item 'Sensor Control' : Interface {
				ref item :> exchangeItems : 'Sensor Order' [0..*];
				ref item :> exchangeItems : 'Sensor Status' [0..*];
			}
			item 'Sensor Maintenance' : Interface {
				ref item :> exchangeItems : 'Sensor Order' [0..*];
			}
			item Controller_to_User : Interface {
				ref item :> exchangeItems : 'Sensor Status' [0..*];
			}
		}
		package Data;
		package Structure {
			private import Data::*;
			private import Functions::*;
			part 'Logical System' : Component {
				allocation : Realization allocate SA::Structure::System to self;
				// COMP-09: the sub-components. COMP-08: the functions allocated to them (Capture Movement to Optics, a sub-component of Sensor Unit)
				part 'Sensor Unit' : Component {
					perform 'Root Logical Function'.'Light Surface';
					part Optics : Component {
						perform 'Root Logical Function'.'Capture Movement';
					}
					// CP-02, CP-03, CP-04, CP-06: a bidirectional port that requires two interfaces; MIG-19: no feature comes from the interfaces
					port 'CP 2' : ComponentPort {
						// CE-04: the exchange item conveyed by the exchanges Cable and Debug Cable
						out item sensorStatus : Interfaces::'Sensor Status' [0..*];
						in [0..*] : ExchangeItem;
						ref item :>> requiredInterfaces = (Interfaces::'Sensor Control', Interfaces::'Sensor Maintenance');
					}
					// [V26.32] CP-04, MIG-99: the function is performed by a sub-component: reached through it (degraded variant, reported)
					allocation : FunctionPortAllocation allocate Optics.'Capture Movement'.'FOP 1' to 'CP 2';
					port 'CP 3' : ComponentPort {
						in [0..*] : ExchangeItem;
					}
					// MS-01: a state machine of the component (a state, not a mode); the empty regions of the states are not written
					#undergoneStates exhibit state 'Sensor States' [1] {
						state Healthy;
						state Failed;
					}
				}
				part Controller : Component {
					perform 'Root Logical Function'.'Transform Data';
					perform 'Root Logical Function'.'Update Pointer';
					port 'CP 1' : ComponentPort {
						in item sensorStatus : Interfaces::'Sensor Status' [0..*];
						out [0..*] : ExchangeItem;
						ref item :>> providedInterfaces = (Interfaces::'Sensor Control', Interfaces::'Sensor Maintenance');
					}
					allocation : FunctionPortAllocation allocate 'Transform Data'.'FIP 1' to 'CP 1';
					// MS-01, MS-14: a machine of modes; the function 'Transform Data' is available in its two modes
					#modes exhibit state 'Controller Modes' [1] {
						state Idle {
							perform 'Root Logical Function'.'Transform Data' [0..*];
						}
						state Tracking {
							perform 'Root Logical Function'.'Transform Data' [0..*];
						}
					}
				}
				// CE-01, EA-01: two component exchanges between the same ports; 'Cable' carries the functional exchange 'Optical Data'
				interface Cable : ComponentExchange connect 'Sensor Unit'.'CP 2' to Controller.'CP 1' {
					// CE-04, CE-09: the conveyed exchange item and its mechanism
					flow : EventMechanism of Interfaces::'Sensor Status' from cp1.sensorStatus to cp2.sensorStatus;
					allocation : ExchangeAllocation allocate 'Root Logical Function'.'Optical Data' to self;
				}
				interface 'Debug Cable' : ComponentExchange connect 'Sensor Unit'.'CP 2' to Controller.'CP 1' {
					flow : EventMechanism of Interfaces::'Sensor Status' from cp1.sensorStatus to cp2.sensorStatus;
				}
				// VIEW-01, VIEW-05, VIEW-06: the diagram LAB is owned by the component; it exposes the 24 elements it displays (the function ports are not exposed)
				view '[LAB] Base' : LAB {
					expose 'Debug Cable';
					expose 'Hand Contact';
					expose 'Root Logical Function'::'Capture Movement';
					expose 'Root Logical Function'::'Light Command';
					expose 'Root Logical Function'::'Light Surface';
					expose 'Root Logical Function'::'Motion Vector';
					expose 'Root Logical Function'::'Move Mouse';
					expose 'Root Logical Function'::'Optical Data';
					expose 'Root Logical Function'::'Optical Quality';
					expose 'Root Logical Function'::'Pointer Position';
					expose 'Root Logical Function'::'Sensor Command';
					expose 'Root Logical Function'::'Transform Data';
					expose 'Root Logical Function'::'Update Pointer';
					expose 'Root Logical Function'::'Watch Pointer';
					expose 'Root Logical Function'::Motion;
					expose 'Sensor Unit';
					expose 'Sensor Unit'::'CP 2';
					expose 'Sensor Unit'::'CP 3';
					expose 'Sensor Unit'::Optics;
					expose Cable;
					expose Controller;
					expose Controller::'CP 1';
					expose User;
					expose User::'CP 1';
				}
			}
			// COMP-02, COMP-08: an actor, sibling of the system, with the functions allocated to it
			part User : Component {
				:>> isActor = true;
				perform 'Root Logical Function'.'Move Mouse';
				perform 'Root Logical Function'.'Watch Pointer';
				port 'CP 1' : ComponentPort {
					out [0..*] : ExchangeItem;
				}
			}
			interface 'Hand Contact' : ComponentExchange connect User.'CP 1' to 'Logical System'.'Sensor Unit'.'CP 3';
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
			// [V26.23] CAP-01, CAP-04: a physical capability that involves the two physical components (created by Capella)
			occurrence 'Deploy Tracking' : Capability {
				ref part :>> involvedComponents = ('Physical System'.'Compute Node', 'Physical System'.'Tracking Software', 'Physical System'.'Tracking Logger');

				// [V26.23] SC-01: an ES of the Physical Architecture, two lifelines (a node and a behavior component), no message. SC-17: it realizes [ES] Read movement of the LA (REAL-01)
				action '[ES] Deploy tracking' : Scenario {
					allocation : Realization allocate LA::Capabilities::'Track Movement'.'[ES] Read movement' to self;
					ref part 'Compute Node' :> 'Physical System'.'Compute Node';
					ref part 'Tracking Software' :> 'Physical System'.'Tracking Software';
					ref part 'Tracking Logger' :> 'Physical System'.'Tracking Logger';
					// [V26.30] SC-07: a message that carries a component exchange: an interface usage that specializes it, between the ports of the two lifelines
					interface 'C 1' :> 'Physical System'.'C 1' connect 'Tracking Software'.'CP 1' to 'Tracking Logger'.'CP 1';
					view '[ES] Deploy tracking' : ES {
						expose 'Compute Node';
						expose 'Tracking Software';
						expose 'Tracking Logger';
					}
				}
			}
		}
		package Interfaces;
		package Data;
		package Structure {
			private import Data::*;
			private import Functions::*;
			part 'Physical System' : Component {
				allocation : Realization allocate LA::Structure::'Logical System' to self;
				// COMP-04: a node and a behavior component of the physical system (no deployment, no port)
				part 'Compute Node' : NodeComponent;
				part 'Tracking Software' : BehaviorComponent {
					port 'CP 1' : ComponentPort {
						out [0..*] : ExchangeItem;
					}
				}
				part 'Tracking Logger' : BehaviorComponent {
					port 'CP 1' : ComponentPort {
						in [0..*] : ExchangeItem;
					}
				}
				// CE-01, CE-02, CE-03, CP-02: a component exchange between two ports (Out to In) without exchange item, created for the message of [ES] Deploy tracking
				interface 'C 1' : ComponentExchange connect 'Tracking Software'.'CP 1' to 'Tracking Logger'.'CP 1';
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
