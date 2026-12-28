// Copyright (c) 2026 Obeo.
// This program and the accompanying materials are made available under the terms of the
// Eclipse Public License v2.0 which accompanies this distribution, and is available at
// https://www.eclipse.org/legal/epl-2.0/
//
// SPDX-License-Identifier: EPL-2.0

occurrence def 'MappingTest-22-ModesStates' {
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
				action Work : Function;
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
			part Office : Component {
				perform 'Root Operational Activity'.Work;
				// [V22M.02, V22M.24, V22M.26] MS-01: a machine of states of an operational entity; MS-12: function performed during the state;
				// MS-14, MIG-43: 'Work' is also available in 'open', not repeated because 'do' already performs it
				#undergoneStates exhibit state 'Office States' [1] {
					transition first start then open;
					state open {
						do 'Root Operational Activity'.Work;
					}
					state closed;
					// [V22M.11] MS-07: no trigger, reported
					transition close first open then closed;
					view 'MSM Office' : MSM {
						expose Structure::Office::'Office States'::open;
						expose Functions::'Root Operational Activity'::Work;
						expose Structure::Office::'Office States'::closed;
						expose Structure::Office::'Office States'::close;
					}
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
				view SDFB : Arcadia::SDFB {
					expose 'Move Cursor';
					expose 'Light Surface';
					expose 'Run Self Test';
					expose 'Log Event';
					expose 'Notify User';
					expose 'Command Mouse';
					expose 'Power On';
					expose 'Power Off';
					expose Motion;
					expose Alert;
				}
				action 'Move Cursor' : Function {
					in 'FIP 1' [0..*] : ExchangeItem;
					out 'FOP 1' [0..*] : ExchangeItem;
				}
				action 'Light Surface' : Function {
					in 'FIP 1' [0..*] : ExchangeItem;
				}
				action 'Run Self Test' : Function {
					out 'FOP 1' [0..*] : ExchangeItem;
				}
				action 'Log Event' : Function {
					in 'FIP 1' [0..*] : ExchangeItem;
				}
				action 'Notify User' : Function {
					in 'FIP 1' [0..*] : ExchangeItem;
				}
				action 'Command Mouse' : Function {
					out 'FOP 1' [0..*] : ExchangeItem;
					out 'FOP 2' [0..*] : ExchangeItem;
				}
				flow 'Power On' : FunctionalExchange from 'Command Mouse'.'FOP 1' to 'Move Cursor'.'FIP 1';
				flow 'Power Off' : FunctionalExchange from 'Command Mouse'.'FOP 2' to 'Light Surface'.'FIP 1' {
					ref item :>> payload : 'Power Off Cmd' [*];
				}
				flow Motion : FunctionalExchange from 'Move Cursor'.'FOP 1' to 'Notify User'.'FIP 1' {
					ref item :> payload : 'Motion X' [0..*];
					ref item :> payload : 'Motion Y' [0..*];
				}
				flow Alert : FunctionalExchange from 'Run Self Test'.'FOP 1' to 'Log Event'.'FIP 1' {
					ref item :>> payload : Interfaces::Alert [*];
				}
				action track : FunctionalChain {
					perform action 'Move Cursor' references 'Root System Function'.'Move Cursor' :> involvedFunctions;
					perform action 'Command Mouse' references 'Root System Function'.'Command Mouse' :> involvedFunctions;
					perform action 'Notify User' references 'Root System Function'.'Notify User' :> involvedFunctions;
					flow :> 'Root System Function'.'Power On', involvedFunctionalExchanges from 'Command Mouse'.'FOP 1' to 'Move Cursor'.'FIP 1';
					flow :> 'Root System Function'.Motion, involvedFunctionalExchanges from 'Move Cursor'.'FOP 1' to 'Notify User'.'FIP 1';
				}
			}
		}
		package Capabilities {
			private import Functions::*;
			private import Structure::*;
		}
		package Interfaces {
			item def 'Power Off Cmd' :> ExchangeItem;
			item def 'Motion X' :> ExchangeItem;
			item def 'Motion Y' :> ExchangeItem;
			item def 'Sensor Failure' :> ExchangeItem;
			item def 'Sensor Repaired' :> ExchangeItem;
			item def Alert :> ExchangeItem;
			// [V22M.16] MS-20: the item created for a function that triggers a transition, named after the function (OP-MS-ITEM)
			item def 'Run Self Test' :> ExchangeItem;
			// [V22M.13] MS-08: the item created for a functional exchange without exchange item, named after the exchange (OP-MS-ITEM)
			item def 'Power On' :> ExchangeItem;
			// [V22M.16] MS-20: 'Move Cursor' triggers 'switch'
			item def 'Move Cursor' :> ExchangeItem;
		}
		package Data {
			item def Controller {
				action reset;
			}
			// [V22M.05] MS-17: the state machine owned by a class is not translated
		}
		package Structure {
			private import Data::*;
			private import Functions::*;
			// [V22M.10] MS-06, MIG-38: the sub-modes a history can resume ('active' has a deep history: 'precise' below gets its own)
			enum def 'active Modes' { enum precise; enum fast; }
			enum def 'precise Modes' { enum coarse; enum fine; }
			// [V22M.10] MS-06, MIG-38: 'sleeping' has a shallow history
			enum def 'sleeping Modes' { enum light; enum deep; }
			// [V22M.37] MS-16: a fork whose branches do not lead to the initial state of each region: the target of each region is an enumeration
			enum def 'failed log States' { enum logging; }
			enum def 'failed led States' { enum blinking; enum steady; }
			part System : Component {
				perform 'Root System Function'.'Move Cursor';
				perform 'Root System Function'.'Light Surface';
				perform 'Root System Function'.'Run Self Test';
				perform 'Root System Function'.'Log Event';
				perform 'Root System Function'.'Notify User';
				port 'CP 1' : ComponentPort {
					in [0..*] : ExchangeItem;
				}
				allocation : FunctionPortAllocation allocate 'Move Cursor'.'FIP 1' to 'CP 1';
				allocation : FunctionPortAllocation allocate 'Light Surface'.'FIP 1' to 'CP 1';
				// [V22M.10] MS-06, MIG-38: last sub-mode of each composite mode with a history, and the "resuming" boolean of the
				// composite that owns the history (deep history: 'precise' shares the boolean of 'active')
				attribute 'active last' : 'active Modes' := 'active Modes'::precise;
				attribute 'active resuming' : Boolean := false;
				attribute 'precise last' : 'precise Modes' := 'precise Modes'::coarse;
				attribute 'sleeping last' : 'sleeping Modes' := 'sleeping Modes'::light;
				attribute 'sleeping resuming' : Boolean := false;
				// [V22M.37] MS-16: general fork: the boolean that says the composite state is entered through a fork, and the target of each region
				attribute 'failed forking' : Boolean := false;
				attribute 'failed log target' : 'failed log States' := 'failed log States'::logging;
				attribute 'failed led target' : 'failed led States' := 'failed led States'::blinking;
				// [V22M.04] MIG-35: the empty machines ('System State Machine' created by Capella, 'User States') are not written
				// [V22M.31] MS-18: the derived references of the states (referencedStates, involvedStates) are not written
				// [V22M.01, V22M.03] MS-01, MS-02: a machine of modes (all its states are Capella modes)
				#modes exhibit state 'Operating Modes' [1] {
					// [V22M.08] MS-04: initial pseudo-state
					transition 'start to off' first start then off;
					state off;
					// [V22M.06] MS-03: one non-empty region (the empty default region of a Capella state is ignored, MIG-36)
					state on {
						// [V22M.24] MS-12: two functions on entry go in an action
						entry action { perform 'Root System Function'.'Run Self Test'; perform 'Root System Function'.'Notify User'; }
						transition 'start to idle' first start then idle;
						do 'Root System Function'.'Light Surface';
						exit 'Root System Function'.'Log Event';
						// [V22M.26] MS-14, MIG-43: 'Light Surface' is also available in 'on' and 'idle': not written, 'do' already performs it
						state idle;
						// [V22M.25] MS-14, FC-10: a function and a functional chain available in a mode
						state tracking {
							perform 'Root System Function'.track [0..*];
							perform 'Root System Function'.'Move Cursor' [0..*];
						}
						// [V22M.13, V22M.19] MS-08, MIG-39: an exchange with two items: the first one is accepted, the other one is kept in doc
						transition 'start tracking' first idle accept Interfaces::'Motion X' then tracking { doc /* Other items of Motion: Motion Y */ }
						// [V22M.16] MS-20: a function as trigger
						transition 'self test' first tracking accept Interfaces::'Run Self Test' then idle;
						// [V22M.11, V22M.14, V22M.22, V22M.23] MS-08 (exchange item as trigger), MS-11 (function as effect), MS-19 (kind external, not translated): self-transition
						transition refresh first idle accept Interfaces::'Sensor Repaired' do 'Root System Function'.'Log Event' then idle;
						// [V22M.08, V22M.22] MS-04 (final), MS-11 (functional exchange as effect): no trigger, reported
						transition finish first tracking do send new Interfaces::Alert() then done;
					}
					state maintenance;
					// [V22M.32] MIG-16: a mode named with a reserved word
					state 'entry';
					// [V22M.12, V22M.19, V22M.23] MIG-41: a transition between two levels, written in the common ancestor; MIG-39: two triggers, one transition per trigger (the second one is named 'emergency (2)');
					// MS-19: kind local, not translated
					transition emergency first on.idle accept Interfaces::'Sensor Failure' then off;
					transition 'emergency (2)' first on.idle accept Interfaces::'Power Off Cmd' via 'CP 1' then off;
					// [V22M.13, V22M.15] MS-08: the functional exchange arrives through the port of the system (allocated to 'Commands')
					transition 'power on' first off accept Interfaces::'Power On' via 'CP 1' then on;
					// [V22M.15, V22M.20] MS-08 (item of the exchange), MS-09 (trigger description)
					transition 'power off' first on accept Interfaces::'Power Off Cmd' via 'CP 1' then off { doc /* Trigger: button held for 3 s */ }
					// [V22M.09, V22M.18, V22M.21] MS-05, MIG-37: the choice is split, one transition per branch from the source; MS-13, MIG-40: change
					// event with a free text, kept in doc; MS-10: guard in doc
					transition 'battery ok' first off then maintenance { doc /* Trigger (change event battery drained): when battery level < 5 %; Guard: battery level > 20 % */ }
					transition 'battery low' first off then 'entry' { doc /* Branch: otherwise; Trigger (change event battery drained): when battery level < 5 % */ }
					// [V22M.17, V22M.33] MS-21: an operation as trigger, kept in doc
					// MS-13: a time event (AFTER) as second trigger: free text in Capella, kept in doc (MIG-40)
					transition timeout first maintenance then off { doc /* Trigger (operation): reset; Trigger (time event after delay): after 5 [s] */ }
					// [V22M.11, V22M.28] MS-07, MIG-42: a transition without name and without trigger stays unnamed, unless a realization of a following perspective designates it: it is named 'source to target'
					transition 'entry to off' first 'entry' then off;
					// [V22M.33] MS-13: a time event (AT) beside an exchange item trigger, kept in doc (MIG-40)
					transition retire first maintenance accept Interfaces::Alert then done { doc /* Trigger (time event end of life): at 2030-01-01 */ }
					view 'MSM Operating Modes' : MSM {
						expose Structure::System::'Operating Modes'::off;
						expose Structure::System::'Operating Modes'::on;
						expose Structure::System::'Operating Modes'::on::idle;
						expose Structure::System::'Operating Modes'::on::tracking;
						expose Functions::'Root System Function'::'Run Self Test';
						expose Functions::'Root System Function'::'Notify User';
						expose Functions::'Root System Function'::'Light Surface';
						expose Functions::'Root System Function'::'Log Event';
						expose Structure::System::'Operating Modes'::maintenance;
						expose Structure::System::'Operating Modes'::'entry';
						expose Structure::System::'Operating Modes'::'power on';
						expose Structure::System::'Operating Modes'::'power off';
						expose Structure::System::'Operating Modes'::'battery ok';
						expose Structure::System::'Operating Modes'::'battery low';
						expose Structure::System::'Operating Modes'::timeout;
						expose Structure::System::'Operating Modes'::'entry to off';
						expose Structure::System::'Operating Modes'::retire;
						expose Structure::System::'Operating Modes'::on::'start tracking';
						expose Structure::System::'Operating Modes'::on::'self test';
						expose Structure::System::'Operating Modes'::on::refresh;
						expose Structure::System::'Operating Modes'::on::finish;
						expose Structure::System::'Operating Modes'::emergency;
					}
				}
				// [V22M.01, V22M.03, V22M.07] MS-01: a machine of states; MS-03: two non-empty regions, concurrent
				#undergoneStates exhibit state 'Sensor States' [1] parallel {
					state 'Default Region' {
						transition 'start to healthy' first start then healthy;
						state healthy;
						// [V22M.07] MS-03: concurrent regions in a state
						state failed parallel {
							// [V22M.37] MS-16: the boolean is reset when the composite state is left
							exit action { assign 'failed forking' := false; }
							state log {
								// [V22M.37] MS-16: general fork: the region starts in a dispatch state that sends to the target of the fork
								transition 'start to dispatch' first start then dispatch;
								state dispatch;
								transition first dispatch if not 'failed forking' then logging;
								transition first dispatch if 'failed forking' and 'failed log target' == 'failed log States'::logging then logging;
								state logging;
								// [V22M.30] MS-16: join, source in the region 'log' (the region ends in 'done'; unnamed transition, named for its realization, MIG-42)
								transition 'logging to done' first logging then done;
							}
							state led {
								transition 'start to dispatch' first start then dispatch;
								state dispatch;
								transition first dispatch if not 'failed forking' then blinking;
								transition first dispatch if 'failed forking' and 'failed led target' == 'failed led States'::blinking then blinking;
								transition first dispatch if 'failed forking' and 'failed led target' == 'failed led States'::steady then steady;
								state blinking;
								state steady;
								// [V22M.30] MS-16: entry and exit points, transient states of the composite state (with transitions: one into the entry point, one from the exit point)
								state 'EntryPoint  4';
								state resume;
								state abort;
								// MS-16: join, source in the region 'led'
								transition 'steady to done' first steady then done;
								transition settle first blinking then steady;
								// [V22M.37] MS-16: transitions from an entry point and to an exit point (unnamed: MIG-42)
								transition 'resume to steady' first resume then steady;
								transition 'steady to abort' first steady then abort;
								transition 'EntryPoint  4 to blinking' first 'EntryPoint  4' then blinking;
							}
						}
						transition 'sensor failure' first healthy accept Interfaces::'Sensor Failure' then failed;
						transition 'sensor repaired' first failed accept Interfaces::'Sensor Repaired' then healthy;
						// [V22M.30] MS-16: terminate, a state that stops the machine; 'shutdown' leads to it
						state 'Terminate  6' { do action { terminate 'Sensor States'; } }
						// MS-16: join, 'merge' leaves 'failed' when both regions are done ('merge' is a reserved word, quoted)
						transition 'merge' first failed then healthy;
						// MS-16: fork, the branches lead to the initial state of each region: the transition enters 'failed'
						transition split first healthy then failed;
						transition shutdown first failed then 'Terminate  6';
						// [V22M.37] MS-16: general fork: the regions start in the states chosen by the fork, the transition enters 'failed'
						transition 'split late' first healthy do action { assign 'failed log target' := 'failed log States'::logging; assign 'failed led target' := 'failed led States'::steady; assign 'failed forking' := true; } then failed;
						// [V22M.37] MS-16: a transition into an entry point of a nested state, and one out of an exit point
						transition 'healthy to resume' first healthy then failed.led.resume;
						transition 'healthy to EntryPoint  4' first healthy then failed.led.'EntryPoint  4';
						transition 'jump out' first failed.led.abort then healthy;
					}
					state Watchdog {
						state armed;
						state tripped;
						transition trip first armed then tripped { doc /* Trigger (change event battery drained): when battery level < 5 % */ }
						transition rearm first tripped accept Interfaces::'Sensor Repaired' then armed;
					}
					view 'MSM Sensor' : MSM {
						expose Structure::System::'Sensor States'::'Default Region'::'Terminate  6';
						expose Structure::System::'Sensor States'::'Default Region'::healthy;
						expose Structure::System::'Sensor States'::'Default Region'::failed;
						expose Structure::System::'Sensor States'::'Default Region'::failed::led::'EntryPoint  4';
						expose Structure::System::'Sensor States'::'Default Region'::failed::led::resume;
						expose Structure::System::'Sensor States'::'Default Region'::failed::led::abort;
						expose Structure::System::'Sensor States'::'Default Region'::failed::log::logging;
						expose Structure::System::'Sensor States'::'Default Region'::failed::led::blinking;
						expose Structure::System::'Sensor States'::'Default Region'::failed::led::steady;
						expose Structure::System::'Sensor States'::'Default Region'::'sensor failure';
						expose Structure::System::'Sensor States'::'Default Region'::'sensor repaired';
						expose Structure::System::'Sensor States'::'Default Region'::split;
						expose Structure::System::'Sensor States'::'Default Region'::failed::led::'steady to done';
						expose Structure::System::'Sensor States'::'Default Region'::failed::log::'logging to done';
						expose Structure::System::'Sensor States'::'Default Region'::'merge';
						expose Structure::System::'Sensor States'::'Default Region'::shutdown;
						expose Structure::System::'Sensor States'::'Default Region'::failed::led::settle;
						expose Structure::System::'Sensor States'::'Default Region'::'split late';
						expose Structure::System::'Sensor States'::'Default Region'::failed::led::'resume to steady';
						expose Structure::System::'Sensor States'::'Default Region'::'jump out';
						expose Structure::System::'Sensor States'::'Default Region'::failed::led::'EntryPoint  4 to blinking';
					}
					view 'MSM Watchdog' : MSM {
						expose Structure::System::'Sensor States'::Watchdog::armed;
						expose Structure::System::'Sensor States'::Watchdog::tripped;
						expose Structure::System::'Sensor States'::Watchdog::trip;
						expose Structure::System::'Sensor States'::Watchdog::rearm;
					}
				}
				// [V22M.03, V22M.10] MS-06: histories, emulated
				#modes exhibit state 'Power Modes' [1] {
					transition 'start to stopped' first start then stopped;
					// [V22M.36] MS-04, MS-05, MIG-44: an initial pseudo-state followed by a choice: the initial transition has one target, so the choice becomes a state and each branch a transition
					state stopped {
						transition first start then 'Start type';
						state 'Start type';
						state 'cold start';
						state 'warm start';
						transition first 'Start type' then 'cold start';
						transition first 'Start type' then 'warm start';
					}
					// [V22M.10] deep history: 'active' and 'precise' each have a dispatch
					state active {
						transition 'start to dispatch' first start then dispatch;
						state dispatch;
						transition first dispatch if not 'active resuming' then precise;
						transition first dispatch if 'active resuming' and 'active last' == 'active Modes'::precise then precise;
						transition first dispatch if 'active resuming' and 'active last' == 'active Modes'::fast then fast;
						state precise {
							entry action { assign 'active last' := 'active Modes'::precise; }
							transition 'start to dispatch' first start then dispatch;
							state dispatch;
							transition first dispatch if not 'active resuming' then coarse;
							transition first dispatch if 'active resuming' and 'precise last' == 'precise Modes'::coarse then coarse;
							transition first dispatch if 'active resuming' and 'precise last' == 'precise Modes'::fine then fine;
							state coarse {
								entry action { assign 'precise last' := 'precise Modes'::coarse; assign 'active resuming' := false; }
							}
							state fine {
								entry action { assign 'precise last' := 'precise Modes'::fine; assign 'active resuming' := false; }
							}
							transition refine first coarse accept Interfaces::'Motion X' then fine;
							// [V22M.39] VIEW-05: a diagram attached to the region of a composite mode (precise) is owned by that mode (MIG-51); VIEW-06: its states and named transitions are exposed
							view 'MSM precise' : MSM {
								expose Structure::System::'Power Modes'::active::precise::coarse;
								expose Structure::System::'Power Modes'::active::precise::fine;
								expose Structure::System::'Power Modes'::active::precise::refine;
							}
						}
						state fast {
							entry action { assign 'active last' := 'active Modes'::fast; assign 'active resuming' := false; }
						}
						transition switch first precise accept Interfaces::'Move Cursor' then fast;
					}
					// [V22M.10] shallow history, no initial sub-mode: the first sub-mode is taken and reported (MS-06)
					state sleeping {
						transition first start then dispatch;
						state dispatch;
						transition first dispatch if not 'sleeping resuming' then light;
						transition first dispatch if 'sleeping resuming' and 'sleeping last' == 'sleeping Modes'::light then light;
						transition first dispatch if 'sleeping resuming' and 'sleeping last' == 'sleeping Modes'::deep then deep;
						state light {
							entry action { assign 'sleeping last' := 'sleeping Modes'::light; assign 'sleeping resuming' := false; }
						}
						state deep {
							entry action { assign 'sleeping last' := 'sleeping Modes'::deep; assign 'sleeping resuming' := false; }
						}
						transition deepen first light then deep { doc /* Trigger (change event battery drained): when battery level < 5 % */ }
					}
					transition activate first stopped accept Interfaces::'Power On' via 'CP 1' then active;
					transition deactivate first active accept Interfaces::'Power Off Cmd' via 'CP 1' then stopped;
					transition sleep first active accept Interfaces::'Sensor Failure' then sleeping;
					// [V22M.10] the transition to the history sets the boolean and targets the composite mode
					transition 'wake up' first sleeping accept Interfaces::'Sensor Repaired' do action { assign 'active resuming' := true; } then active;
					transition doze first stopped do action { assign 'sleeping resuming' := true; } then sleeping;
					view 'MSM Power' : MSM {
						expose Structure::System::'Power Modes'::stopped;
						expose Structure::System::'Power Modes'::stopped::'Start type';
						expose Structure::System::'Power Modes'::stopped::'cold start';
						expose Structure::System::'Power Modes'::stopped::'warm start';
						expose Structure::System::'Power Modes'::active;
						expose Structure::System::'Power Modes'::active::precise;
						expose Structure::System::'Power Modes'::active::precise::coarse;
						expose Structure::System::'Power Modes'::active::precise::fine;
						expose Structure::System::'Power Modes'::active::fast;
						expose Structure::System::'Power Modes'::sleeping;
						expose Structure::System::'Power Modes'::sleeping::light;
						expose Structure::System::'Power Modes'::sleeping::deep;
						expose Structure::System::'Power Modes'::activate;
						expose Structure::System::'Power Modes'::deactivate;
						expose Structure::System::'Power Modes'::sleep;
						expose Structure::System::'Power Modes'::'wake up';
						expose Structure::System::'Power Modes'::active::switch;
						expose Structure::System::'Power Modes'::doze;
						expose Structure::System::'Power Modes'::sleeping::deepen;
						expose Structure::System::'Power Modes'::active::precise::refine;
					}
				}
			}
			part User : Component {
				:>> isActor = true;
				perform 'Root System Function'.'Command Mouse';
				port 'CP 1' : ComponentPort {
					out [0..*] : ExchangeItem;
				}
				allocation : FunctionPortAllocation allocate 'Command Mouse'.'FOP 1' to 'CP 1';
				allocation : FunctionPortAllocation allocate 'Command Mouse'.'FOP 2' to 'CP 1';
			}
			interface Commands : ComponentExchange connect User.'CP 1' to System.'CP 1' {
				allocation : ExchangeAllocation allocate 'Root System Function'.'Power On' to self;
				allocation : ExchangeAllocation allocate 'Root System Function'.'Power Off' to self;
			}
			view SAB : Arcadia::SAB {
				expose Structure::System;
				expose Structure::System::'CP 1';
				expose Structure::User;
				expose Structure::User::'CP 1';
				expose Structure::Commands;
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
				action 'Move Cursor' : Function {
					allocation : Realization allocate SA::Functions::'Root System Function'.'Move Cursor' to self;
					in 'FIP 1' [0..*] : ExchangeItem;
					out 'FOP 1' [0..*] : ExchangeItem;
				}
				action 'Light Surface' : Function {
					allocation : Realization allocate SA::Functions::'Root System Function'.'Light Surface' to self;
					in 'FIP 1' [0..*] : ExchangeItem;
				}
				action 'Run Self Test' : Function {
					allocation : Realization allocate SA::Functions::'Root System Function'.'Run Self Test' to self;
					out 'FOP 1' [0..*] : ExchangeItem;
				}
				action 'Log Event' : Function {
					allocation : Realization allocate SA::Functions::'Root System Function'.'Log Event' to self;
					in 'FIP 1' [0..*] : ExchangeItem;
				}
				action 'Notify User' : Function {
					allocation : Realization allocate SA::Functions::'Root System Function'.'Notify User' to self;
					in 'FIP 1' [0..*] : ExchangeItem;
				}
				// [V22M.35] MIG-52: a leaf function not allocated in LA (DWF_DC_14 kept in Capella): migrated like the others, no perform line
				action 'Command Mouse' : Function {
					allocation : Realization allocate SA::Functions::'Root System Function'.'Command Mouse' to self;
					out 'FOP 1' [0..*] : ExchangeItem;
					out 'FOP 2' [0..*] : ExchangeItem;
				}
				flow 'Power On' : FunctionalExchange from 'Command Mouse'.'FOP 1' to 'Move Cursor'.'FIP 1' {
					allocation : Realization allocate SA::Functions::'Root System Function'.'Power On' to self;
				}
				flow 'Power Off' : FunctionalExchange from 'Command Mouse'.'FOP 2' to 'Light Surface'.'FIP 1' {
					allocation : Realization allocate SA::Functions::'Root System Function'.'Power Off' to self;
					ref item :>> payload : SA::Interfaces::'Power Off Cmd' [*];
				}
				flow Motion : FunctionalExchange from 'Move Cursor'.'FOP 1' to 'Notify User'.'FIP 1' {
					allocation : Realization allocate SA::Functions::'Root System Function'.Motion to self;
					ref item :> payload : SA::Interfaces::'Motion X' [0..*];
					ref item :> payload : SA::Interfaces::'Motion Y' [0..*];
				}
				flow Alert : FunctionalExchange from 'Run Self Test'.'FOP 1' to 'Log Event'.'FIP 1' {
					allocation : Realization allocate SA::Functions::'Root System Function'.Alert to self;
					ref item :>> payload : SA::Interfaces::Alert [*];
				}
			}
		}
		package Capabilities {
			private import Functions::*;
			private import Structure::*;
		}
		package Interfaces;
		package Data {
			item def Controller {
				action reset;
			}
		}
		package Structure {
			private import Data::*;
			private import Functions::*;
			enum def 'active Modes' { enum precise; enum fast; }
			enum def 'precise Modes' { enum coarse; enum fine; }
			enum def 'sleeping Modes' { enum light; enum deep; }
			// [V22M.37] MS-16: general fork: the target of each region is an enumeration
			enum def 'failed log States' { enum logging; }
			enum def 'failed led States' { enum blinking; enum steady; }
			part 'Logical System' : Component {
				allocation : Realization allocate SA::Structure::System to self;
				// [V22M.34] COMP-08: the five functions are allocated to the Logical System (as in SA), so the LA is a valid Capella model
				perform 'Root Logical Function'.'Move Cursor';
				perform 'Root Logical Function'.'Light Surface';
				perform 'Root Logical Function'.'Run Self Test';
				perform 'Root Logical Function'.'Log Event';
				perform 'Root Logical Function'.'Notify User';
				port 'CP 1' : ComponentPort {
					in [0..*] : ExchangeItem;
				}
				allocation : FunctionPortAllocation allocate 'Move Cursor'.'FIP 1' to 'CP 1';
				allocation : FunctionPortAllocation allocate 'Light Surface'.'FIP 1' to 'CP 1';
				attribute 'active last' : 'active Modes' := 'active Modes'::precise;
				attribute 'active resuming' : Boolean := false;
				attribute 'precise last' : 'precise Modes' := 'precise Modes'::coarse;
				attribute 'sleeping last' : 'sleeping Modes' := 'sleeping Modes'::light;
				attribute 'sleeping resuming' : Boolean := false;
				// [V22M.37] MS-16: general fork: the boolean and the target of each region
				attribute 'failed forking' : Boolean := false;
				attribute 'failed log target' : 'failed log States' := 'failed log States'::logging;
				attribute 'failed led target' : 'failed led States' := 'failed led States'::blinking;
				// [V22M.27, V22M.28] MS-15: each mode, state and named transition realizes the one of SA; the realization of an
				// unnamed transition cannot be written (MIG-42), that of 'check' disappears with the choice (MIG-37)
				#modes exhibit state 'Operating Modes' [1] {
					transition first start then off { allocation : Realization allocate SA::Structure::System.'Operating Modes'.'start to off' to self; }
					state off {
						allocation : Realization allocate SA::Structure::System.'Operating Modes'.off to self;
					}
					state on {
						allocation : Realization allocate SA::Structure::System.'Operating Modes'.on to self;
						entry action { perform 'Root Logical Function'.'Run Self Test'; perform 'Root Logical Function'.'Notify User'; }
						transition first start then idle { allocation : Realization allocate SA::Structure::System.'Operating Modes'.on.'start to idle' to self; }
						do 'Root Logical Function'.'Light Surface';
						exit 'Root Logical Function'.'Log Event';
						state idle {
							allocation : Realization allocate SA::Structure::System.'Operating Modes'.on.idle to self;
						}
						state tracking {
							allocation : Realization allocate SA::Structure::System.'Operating Modes'.on.tracking to self;
							perform 'Root Logical Function'.'Move Cursor' [0..*];
						}
						// [V22M.29] MIG-45: the item created in SA is reused in LA through the exchange or function that realizes the one of SA
						transition 'start tracking' first idle accept SA::Interfaces::'Motion X' then tracking { doc /* Other items of Motion: Motion Y */ allocation : Realization allocate SA::Structure::System.'Operating Modes'.on.'start tracking' to self; }
						transition 'self test' first tracking accept SA::Interfaces::'Run Self Test' then idle { allocation : Realization allocate SA::Structure::System.'Operating Modes'.on.'self test' to self; }
						transition refresh first idle accept SA::Interfaces::'Sensor Repaired' do 'Root Logical Function'.'Log Event' then idle { allocation : Realization allocate SA::Structure::System.'Operating Modes'.on.refresh to self; }
						transition finish first tracking do send new SA::Interfaces::Alert() then done { allocation : Realization allocate SA::Structure::System.'Operating Modes'.on.finish to self; }
					}
					state maintenance {
						allocation : Realization allocate SA::Structure::System.'Operating Modes'.maintenance to self;
					}
					state 'entry' {
						allocation : Realization allocate SA::Structure::System.'Operating Modes'.'entry' to self;
					}
					transition emergency first on.idle accept SA::Interfaces::'Sensor Failure' then off { allocation : Realization allocate SA::Structure::System.'Operating Modes'.emergency to self; }
					transition 'emergency (2)' first on.idle accept SA::Interfaces::'Power Off Cmd' then off;
					transition 'power on' first off accept SA::Interfaces::'Power On' then on { allocation : Realization allocate SA::Structure::System.'Operating Modes'.'power on' to self; }
					transition 'power off' first on accept SA::Interfaces::'Power Off Cmd' then off { doc /* Trigger: button held for 3 s */ allocation : Realization allocate SA::Structure::System.'Operating Modes'.'power off' to self; }
					transition 'battery ok' first off then maintenance { doc /* Trigger (change event battery drained): when battery level < 5 %; Guard: battery level > 20 % */ allocation : Realization allocate SA::Structure::System.'Operating Modes'.'battery ok' to self; }
					transition 'battery low' first off then 'entry' { doc /* Branch: otherwise; Trigger (change event battery drained): when battery level < 5 % */ allocation : Realization allocate SA::Structure::System.'Operating Modes'.'battery low' to self; }
					transition timeout first maintenance then off { doc /* Trigger (operation): reset */ allocation : Realization allocate SA::Structure::System.'Operating Modes'.timeout to self; }
					// [V22M.28] MIG-42: the realization of the unnamed SA transition is written through its generated name
					transition first 'entry' then off { allocation : Realization allocate SA::Structure::System.'Operating Modes'.'entry to off' to self; }
					transition retire first maintenance accept SA::Interfaces::Alert then done { allocation : Realization allocate SA::Structure::System.'Operating Modes'.retire to self; }
				}
				#undergoneStates exhibit state 'Sensor States' [1] parallel {
					state 'Default Region' {
						transition first start then healthy { allocation : Realization allocate SA::Structure::System.'Sensor States'.'Default Region'.'start to healthy' to self; }
						state healthy {
							allocation : Realization allocate SA::Structure::System.'Sensor States'.'Default Region'.healthy to self;
						}
						state failed parallel {
							allocation : Realization allocate SA::Structure::System.'Sensor States'.'Default Region'.failed to self;
							// [V22M.37] MS-16: the boolean is reset when the composite state is left
							exit action { assign 'failed forking' := false; }
							state log {
								transition first start then dispatch { allocation : Realization allocate SA::Structure::System.'Sensor States'.'Default Region'.failed.log.'start to dispatch' to self; }
								state dispatch;
								transition first dispatch if not 'failed forking' then logging;
								transition first dispatch if 'failed forking' and 'failed log target' == 'failed log States'::logging then logging;
								state logging {
									allocation : Realization allocate SA::Structure::System.'Sensor States'.'Default Region'.failed.log.logging to self;
								}
								transition first logging then done { allocation : Realization allocate SA::Structure::System.'Sensor States'.'Default Region'.failed.log.'logging to done' to self; }
							}
							state led {
								transition first start then dispatch { allocation : Realization allocate SA::Structure::System.'Sensor States'.'Default Region'.failed.led.'start to dispatch' to self; }
								state dispatch;
								transition first dispatch if not 'failed forking' then blinking;
								transition first dispatch if 'failed forking' and 'failed led target' == 'failed led States'::blinking then blinking;
								transition first dispatch if 'failed forking' and 'failed led target' == 'failed led States'::steady then steady;
								state blinking {
									allocation : Realization allocate SA::Structure::System.'Sensor States'.'Default Region'.failed.led.blinking to self;
								}
								state steady {
									allocation : Realization allocate SA::Structure::System.'Sensor States'.'Default Region'.failed.led.steady to self;
								}
								state 'EntryPoint  4';
								state resume;
								state abort;
								transition first steady then done { allocation : Realization allocate SA::Structure::System.'Sensor States'.'Default Region'.failed.led.'steady to done' to self; }
								transition settle first blinking then steady { allocation : Realization allocate SA::Structure::System.'Sensor States'.'Default Region'.failed.led.settle to self; }
								// [V22M.37] MS-16: transitions from an entry point and to an exit point, with their realization
								transition first resume then steady { allocation : Realization allocate SA::Structure::System.'Sensor States'.'Default Region'.failed.led.'resume to steady' to self; }
								transition first steady then abort { allocation : Realization allocate SA::Structure::System.'Sensor States'.'Default Region'.failed.led.'steady to abort' to self; }
								transition first 'EntryPoint  4' then blinking { allocation : Realization allocate SA::Structure::System.'Sensor States'.'Default Region'.failed.led.'EntryPoint  4 to blinking' to self; }
							}
						}
						state 'Terminate  6' { do action { terminate 'Sensor States'; } }
						transition 'merge' first failed then healthy { allocation : Realization allocate SA::Structure::System.'Sensor States'.'Default Region'.'merge' to self; }
						transition 'sensor failure' first healthy accept SA::Interfaces::'Sensor Failure' then failed { allocation : Realization allocate SA::Structure::System.'Sensor States'.'Default Region'.'sensor failure' to self; }
						transition 'sensor repaired' first failed accept SA::Interfaces::'Sensor Repaired' then healthy { allocation : Realization allocate SA::Structure::System.'Sensor States'.'Default Region'.'sensor repaired' to self; }
						transition split first healthy then failed { allocation : Realization allocate SA::Structure::System.'Sensor States'.'Default Region'.split to self; }
						transition shutdown first failed then 'Terminate  6' { allocation : Realization allocate SA::Structure::System.'Sensor States'.'Default Region'.shutdown to self; }
						// [V22M.37] MS-16: general fork and transitions into an entry point and out of an exit point, with their realization
						transition 'split late' first healthy do action { assign 'failed log target' := 'failed log States'::logging; assign 'failed led target' := 'failed led States'::steady; assign 'failed forking' := true; } then failed { allocation : Realization allocate SA::Structure::System.'Sensor States'.'Default Region'.'split late' to self; }
						transition first healthy then failed.led.resume { allocation : Realization allocate SA::Structure::System.'Sensor States'.'Default Region'.'healthy to resume' to self; }
						transition first healthy then failed.led.'EntryPoint  4' { allocation : Realization allocate SA::Structure::System.'Sensor States'.'Default Region'.'healthy to EntryPoint  4' to self; }
						transition 'jump out' first failed.led.abort then healthy { allocation : Realization allocate SA::Structure::System.'Sensor States'.'Default Region'.'jump out' to self; }
					}
					state Watchdog {
						state armed {
							allocation : Realization allocate SA::Structure::System.'Sensor States'.Watchdog.armed to self;
						}
						state tripped {
							allocation : Realization allocate SA::Structure::System.'Sensor States'.Watchdog.tripped to self;
						}
						transition trip first armed then tripped { doc /* Trigger (change event battery drained): when battery level < 5 % */ allocation : Realization allocate SA::Structure::System.'Sensor States'.Watchdog.trip to self; }
						transition rearm first tripped accept SA::Interfaces::'Sensor Repaired' then armed { allocation : Realization allocate SA::Structure::System.'Sensor States'.Watchdog.rearm to self; }
					}
				}
				#modes exhibit state 'Power Modes' [1] {
					transition first start then stopped { allocation : Realization allocate SA::Structure::System.'Power Modes'.'start to stopped' to self; }
					state stopped {
						allocation : Realization allocate SA::Structure::System.'Power Modes'.stopped to self;
					}
					state active {
						allocation : Realization allocate SA::Structure::System.'Power Modes'.active to self;
						transition first start then dispatch { allocation : Realization allocate SA::Structure::System.'Power Modes'.active.'start to dispatch' to self; }
						state dispatch;
						transition first dispatch if not 'active resuming' then precise;
						transition first dispatch if 'active resuming' and 'active last' == 'active Modes'::precise then precise;
						transition first dispatch if 'active resuming' and 'active last' == 'active Modes'::fast then fast;
						state precise {
							allocation : Realization allocate SA::Structure::System.'Power Modes'.active.precise to self;
							entry action { assign 'active last' := 'active Modes'::precise; }
							transition first start then dispatch { allocation : Realization allocate SA::Structure::System.'Power Modes'.active.precise.'start to dispatch' to self; }
							state dispatch;
							transition first dispatch if not 'active resuming' then coarse;
							transition first dispatch if 'active resuming' and 'precise last' == 'precise Modes'::coarse then coarse;
							transition first dispatch if 'active resuming' and 'precise last' == 'precise Modes'::fine then fine;
							state coarse {
								allocation : Realization allocate SA::Structure::System.'Power Modes'.active.precise.coarse to self;
								entry action { assign 'precise last' := 'precise Modes'::coarse; assign 'active resuming' := false; }
							}
							state fine {
								allocation : Realization allocate SA::Structure::System.'Power Modes'.active.precise.fine to self;
								entry action { assign 'precise last' := 'precise Modes'::fine; assign 'active resuming' := false; }
							}
							transition refine first coarse accept SA::Interfaces::'Motion X' then fine { allocation : Realization allocate SA::Structure::System.'Power Modes'.active.precise.refine to self; }
						}
						state fast {
							allocation : Realization allocate SA::Structure::System.'Power Modes'.active.fast to self;
							entry action { assign 'active last' := 'active Modes'::fast; assign 'active resuming' := false; }
						}
						transition switch first precise accept SA::Interfaces::'Move Cursor' then fast { allocation : Realization allocate SA::Structure::System.'Power Modes'.active.switch to self; }
					}
					state sleeping {
						allocation : Realization allocate SA::Structure::System.'Power Modes'.sleeping to self;
						transition first start then dispatch;
						state dispatch;
						transition first dispatch if not 'sleeping resuming' then light;
						transition first dispatch if 'sleeping resuming' and 'sleeping last' == 'sleeping Modes'::light then light;
						transition first dispatch if 'sleeping resuming' and 'sleeping last' == 'sleeping Modes'::deep then deep;
						state light {
							allocation : Realization allocate SA::Structure::System.'Power Modes'.sleeping.light to self;
							entry action { assign 'sleeping last' := 'sleeping Modes'::light; assign 'sleeping resuming' := false; }
						}
						state deep {
							allocation : Realization allocate SA::Structure::System.'Power Modes'.sleeping.deep to self;
							entry action { assign 'sleeping last' := 'sleeping Modes'::deep; assign 'sleeping resuming' := false; }
						}
						transition deepen first light then deep { doc /* Trigger (change event battery drained): when battery level < 5 % */ allocation : Realization allocate SA::Structure::System.'Power Modes'.sleeping.deepen to self; }
					}
					transition activate first stopped accept SA::Interfaces::'Power On' then active { allocation : Realization allocate SA::Structure::System.'Power Modes'.activate to self; }
					transition deactivate first active accept SA::Interfaces::'Power Off Cmd' then stopped { allocation : Realization allocate SA::Structure::System.'Power Modes'.deactivate to self; }
					transition sleep first active accept SA::Interfaces::'Sensor Failure' then sleeping { allocation : Realization allocate SA::Structure::System.'Power Modes'.sleep to self; }
					transition 'wake up' first sleeping accept SA::Interfaces::'Sensor Repaired' do action { assign 'active resuming' := true; } then active { allocation : Realization allocate SA::Structure::System.'Power Modes'.'wake up' to self; }
					transition doze first stopped do action { assign 'sleeping resuming' := true; } then sleeping { allocation : Realization allocate SA::Structure::System.'Power Modes'.doze to self; }
				}
				view 'TMP LAB' : LAB;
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
