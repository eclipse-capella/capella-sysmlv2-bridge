// Copyright (c) 2026 Obeo.
// This program and the accompanying materials are made available under the terms of the
// Eclipse Public License v2.0 which accompanies this distribution, and is available at
// https://www.eclipse.org/legal/epl-2.0/
//
// SPDX-License-Identifier: EPL-2.0

// Expected result of the migration of input/MappingTest-22-DataModel.capella.
// Written by hand from the mapping rules (doc/mapping, integrated version), not generated: each line is justified by a rule ID.
// Scope of this case: section 22 Data Model (DATA-01 to DATA-29) and the elements of exchange items (EI-03 to EI-09).
// MIG-x: migration rules not given by the mapping, provisional (travaux/pilote-migration/REGLES-MIGRATION.md).
occurrence def 'MappingTest-22-DataModel' {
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
	// [V22D.30] MIG-28: the standard types and the quantities and units that the model uses are imported at its top, as the default structure does (STRUCT-01)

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
		package Data {
			// [V22D.01] DATA-xx: the Domain Element `Alarm` of the Operational Analysis is not translated (obsolete in Capella, MIG-27, P-31); reported
			// [V22D.01] DATA-01 in the Operational Analysis
			item def Notice;
		}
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
		package Data {
			item def 'Flight Info' :> ExchangeItem;
			// [V22D.23b] An exchange item of the System Analysis that is realized by an exchange item of the Logical Architecture (a second one)
			item def 'Flight Plan' :> ExchangeItem;
			// [V22D.09, V22D.12] DATA-16: the "Predefined Types" package is not reproduced. Boolean, String, Integer, Long, LongLong, Short,
			// Double, Float and the unsigned types are replaced by Boolean, String, Integer, Real and Natural. Byte, Char
			// and Hexadecimal are kept with their constraint, in the Data package, because they are used (Seat, in the
			// Logical Architecture) (MIG-20, to be decided)
			attribute def Byte :> Natural {
				assert constraint { that >= 0 and that <= 255 }
			}
			attribute def Char :> String {
				assert constraint { StringFunctions::Length(that) >= 1 and StringFunctions::Length(that) <= 1 }
			}
			// [V22D.09] The maximum of Hexadecimal is an expression in Capella (2 ** 64 - 1)
			attribute def Hexadecimal :> Natural {
				assert constraint { that >= 0 and that <= (2 ** 64) - 1 }
			}
			item def Flight;
			// [V22D.23d] DATA-01: a class (the Logical Architecture has a primitive class of the same name); DATA-28: its realization is not translated
			item def Airline;
			// [V22D.09] DATA-13, DATA-25: an integer type with no bound
			attribute def Altitude :> Integer;
			// [V22D.23d] DATA-04: an enumeration with no literal; DATA-05: a boolean type and a string type, specializing the standard types. DATA-28: their realizations are not translated
			enum def Mode;
			attribute def Armed :> Boolean;
			attribute def Callsign :> String;
			// [V22D.23d] DATA-17: a collection with no type that types no property is not translated
		}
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
		package Interfaces;
		package Data {

			// [V22D.24, V22D.25] EI-01, EI-03: an exchange item in the Data package, one feature per element, in the order of Capella.
			// The exchange mechanism is Operation: Capella then sets the direction In and the kind Member on the elements
			// whose direction was not set (EI-07: `in`; EI-08: the kind is not translated)
			item def 'Aircraft Status' :> ExchangeItem {
				// [V22D.23b] EI-05: a second exchange item realizes the same System Analysis exchange item as 'Flight Info'
				allocation def :> Realization {
					end realized : SA::Data::'Flight Info';
					end realizing : 'Aircraft Status';
				}
				// [V22D.25, V22D.03] DATA-02 type: a primitive class -> attribute
				in attribute position : Position;
				in attribute phase : FlightPhase;
				in attribute flight : FlightCode;
				// [V22D.25] EI-06: an element that is not composite -> reference
				in ref item movie : Movie;
				// [V22D.25, V22D.06] EI-06: a composite element typed by a class; DATA-09: multiplicity
				in item seat : Seat [0..*];
				// [V22D.25] EI-07: the three directions
				in attribute request : Natural;
				out attribute reply : Boolean;
				inout attribute both : String;
				// [V22D.25] EI-09: the referenced property (Movie::counter) is not translated
				in attribute count : Integer;
				// [V22D.25] An element with no type (MIG-26)
				in attribute untyped;
			}
			// [V22D.23] EI-05: realization of an exchange item (created by the data transition): an allocation definition
			// without name, written in the realizing exchange item
			item def 'Flight Info' :> ExchangeItem {
				allocation def :> Realization {
					end realized : SA::Data::'Flight Info';
					end realizing : 'Flight Info';
				}
				// [V22D.23b] EI-05: one exchange item that realizes two exchange items: one allocation definition per realization, in the order of Capella
				allocation def :> Realization {
					end realized : SA::Data::'Flight Plan';
					end realizing : 'Flight Info';
				}
			}

			// [V22D.05] DATA-06: associations kept by the migration, with their name and their role that is not navigable. The
			// names of the two ends are not in Capella: lowerCamelCase of their class (MIG-29, to be decided)
			// A composition (Cabin.seats); default name of Capella (ELEM-02)
			connection def DataAssociation1 {
				end cabin [1] item cabin : Cabin [1];
				end item seat : Seat [1] crosses cabin.seats;
			}
			connection def Occupies {
				end occupant [0..1] item passenger : Passenger [1];
				end item seat : Seat [1] crosses passenger.seat;
			}
			// [V22D.31] An aggregation (Cabin.occupants), made navigable in both directions in Capella (role cabin moved to Passenger):
			// DATA-06 foresees one role that is not navigable; the association is kept with two ends that cross the
			// feature of the other class (MIG-50, to be decided)
			connection def DataAssociation3 {
				end item cabin : Cabin [1] crosses passenger.cabin;
				end item passenger : Passenger [1] crosses cabin.occupants;
			}
			// [V22D.32] DATA-06, reflexive association (Passenger to Passenger): the two ends would both be named after the
			// class, the second takes the suffix of homonyms (P-40); the role that is not navigable has the name of the
			// navigable property of the same class, of which it becomes a feature: renamed too (MIG-79)
			connection def Accompanies {
				end 'passenger (2)' [1] item passenger : Passenger [1];
				end item 'passenger (2)' : Passenger [1] crosses passenger.passenger;
			}

			// [V22D.16] DATA-19: data values of the package
			attribute maximumSeatNumber : SeatNumber = 400;
			attribute defaultCode : FlightCode = "XX0000";
			attribute seatLimit : SeatNumber = maximumSeatNumber;
			attribute halfSeats : SeatNumber = maximumSeatNumber / 2;
			attribute defaultPriority : Priority = Priority::normal;
			attribute defaultSwitch : OnOff = OnOff::on;
			// [V22D.16] A complex value: values of the properties by redefinition (MIG-22, to be decided)
			attribute origin : Position {
				:>> latitude = 48.85;
				:>> longitude = 2.35;
			}
			// [V22D.16] A unary expression: SUC has no SysML v2 equivalent, written + 1 (MIG-32, to be decided)
			attribute nextSeat : SeatNumber = maximumSeatNumber + 1;
			// [V22D.16] A collection value
			attribute defaultCodes : Codes = ("AF1234", "LH42");
			// [V22D.16] A unary expression NOT; the predefined literal True becomes true (DATA-16)
			attribute notSwitch : Boolean = not true;

			// [V22D.24] PKG-04: a sub-package of Data
			package 'Cabin Data' {
				item def 'Galley Status' :> ExchangeItem {
					// [V22D.28] EI-03: an element typed by a class of the same package. An element named like the type: the simple name
					// would designate the element, so the type is qualified, here and in the other element (MIG-12, to be
					// decided)
					item galley : Data::'Cabin Data'::Galley;
					ref item Galley : Data::'Cabin Data'::Galley;
				}
				// [V22D.24] EI-04: abstract and final are not translated
				item def 'Abstract Status' :> ExchangeItem;
				item def Galley;
				// [V22D.26] An enumeration named like the class Galley of the same package: no Capella error, a name conflict in
				// SysML v2: renamed (MIG-9, to be decided)
				enum def 'Galley (2)';
			}

			// [V22D.27] PKG-04: a class named like its package: a reference from the same package uses the simple name
			package Library {
				item def Library;
				item def Trailer {
					item source : Library;
					// [V22D.27] Two properties with no name (Capella accepts it): named after their type, numbered (MIG-31, to be
					// decided)
					// MIG-31: two properties without a name are written without a name (valid in SysML v2; nothing designates them)
					ref item : Seat;
					ref item : Seat;
					// [V22D.33] MIG-89 (option B): the types String and Boolean of the model add nothing to the standard types: not written,
					// the properties take the standard types
					attribute caption : String;
					attribute available : Boolean;
					// [V22D.33] MIG-89: the type Integer of the model adds a bound: kept, and its own name designates it
					attribute length : Integer;
				}
				// [V22D.33] DATA-13, MIG-89: a model type with the name of a standard type that adds a bound: kept; the standard type is
				// qualified (ScalarValues::) since the simple name would designate the model type itself
				attribute def Integer :> ScalarValues::Integer {
					assert constraint { that <= 600 }
				}
			}

			// [V22D.12] DATA-16, MIG-20: the "Predefined Types" package created by the data transition: none of its kept types
			// (Byte, Char, Hexadecimal) is used in the Logical Architecture, so none is written; their realizations of
			// the types of the System Analysis are not translated (DATA-28); the report lists them

			// [V22D.01] DATA-01, DATA-08: an abstract class
			abstract item def Media {
				// [V22D.07] DATA-11: a read-only property
				constant attribute id : Natural;
				// [V22D.20] DATA-08: an abstract property and an abstract operation
				abstract attribute format : String;
				abstract action play;
			}
			// [V22D.01, V22D.02] DATA-08: a class that specializes another one
			item def Movie :> Media {
				// [V22D.07] DATA-11: a default value
				attribute title : String default "untitled";
				// [V22D.06] DATA-09: multiplicity and order; DATA-10: unique, nothing to write
				attribute languages : String [1..*] ordered;
				attribute rating : Natural [0..1];
				// [V22D.07] DATA-11: read-only with a default value that references a data value
				constant attribute duration : Integer default maximumSeatNumber;
				// [V22D.07] DATA-11: a derived property
				derived attribute isLong : Boolean;
				attribute code : FlightCode;
				// [V22D.08] DATA-12: the four visibilities; PACKAGE is not translated, the property stays public
				private attribute storageKey : String;
				protected attribute internalTag : String;
				attribute packageNote : String;
				// [V22D.06] DATA-10: "Is Unique" not checked: nonunique is not written
				attribute tags : String [0..*];
				// [V22D.06, V22D.19, V22D.21] DATA-21: a null value -> [0..1]; DATA-29 static, DATA-24 final, DATA-26 key: not translated
				attribute counter : Integer [0..1] {
					// DATA-21: the value that codes the absence is kept in the doc
					doc /* Null value: -1 */
				}
				// [V22D.36] DATA-21: a null value on a property [2..4]: the lower bound becomes 0 ([0..4], wider than in Capella)
				attribute slots : Integer [0..4] {
					doc /* Null value: 0 */
				}
				// [V22D.18] DATA-20: bounds of a property, checked or not
				attribute level : Integer;
				attribute grade : Integer;
				// [V22D.04] DATA-04: a composition with no association
				item seats : Seat [1..*];
				// [V22D.03, V22D.13] DATA-17: a collection that types several properties is kept
				attribute codes : Codes;
				attribute position : Position;
				attribute phase : FlightPhase default FlightPhase::climb;
				attribute switch : OnOff;
				// [V22D.03, V22D.07, V22D.22] DATA-27: a value with its unit
				attribute pressure : Pressure default 1013 [Pa];
				attribute speed : Speed;
				attribute ratio : Ratio;
				// [V22D.03] A property with no type (MIG-26)
				attribute untyped;
				// [V22D.20] DATA-23: an operation; DATA-29: passing mode, synchronism and the Exception parameter are not translated
				action seek { in position : Natural; out accepted : Boolean; inout mode : FlightPhase; }
				// [V22D.20] DATA-23: a Return parameter -> calc; its name is kept (MIG-30)
				calc remainingTime { in elapsed : Natural; return result : Integer; }
				// [V22D.35] DATA-20: a property with several values and bounds (see the constraint below)
				attribute scores : Integer [0..*];
				// [V22D.16] DATA-19: a data value owned by a class
				attribute maxRating : Natural = 5;
				// [V22D.18] DATA-20: lengths and bounds of a property. A bound is excluded when its box is unchecked, which is
				// the default of a property: counter has both excluded, level none, grade only its maximum (MIG-21). counter is optional ([0..1]): its bounds hold for each value (forAll)
				assert constraint { StringFunctions::Length(storageKey) >= 4 and StringFunctions::Length(storageKey) <= 16 }
				assert constraint { counter->ControlFunctions::forAll { in v; v > 0 and v < 99 } }
				assert constraint { level >= 1 and level <= 5 }
				assert constraint { grade >= 1 and grade < 5 }
				// [V22D.35] DATA-20: the bounds hold for each value of a property with several values
				assert constraint { scores->ControlFunctions::forAll { in v; v >= 0 and v <= 100 } }
			}
			// [V22D.01] DATA-02: a primitive class
			attribute def Position {
				// [V22D.03] DATA-03: properties typed by a predefined type (Double -> Real, DATA-16)
				attribute latitude : Real;
				attribute longitude : Real;
			}
			// DATA-16: every predefined type, replaced or kept
			item def Seat {
				// [V22D.17] SeatNumber has a null value (DATA-21): the property is optional (MIG-33, interpretation to be confirmed)
				// and a default value (1): written on each property typed by the type that has no value of its own (MIG-34, P-31)
				attribute number : SeatNumber [0..1] default 1;
				attribute row : SA::Data::Byte;
				attribute letter : SA::Data::Char;
				attribute weight : Real;
				attribute serial : Integer;
				attribute big : SA::Data::Hexadecimal;
				attribute count : Natural;
				attribute small : Integer;
				attribute huge : Real;
				attribute level : Integer;
				attribute ulong : Natural;
				attribute ulonglong : Natural;
				attribute longlong : Integer;
				attribute flag : Boolean;
			}
			item def Cabin {
				// [V22D.04] DATA-04: the navigable role of a composition
				item seats : Seat [1..*];
				// [V22D.04] DATA-05, DATA-07: the navigable role of an aggregation -> reference
				ref item occupants : Passenger [0..*];
				// [V22D.14] A collection of classes (SeatList) is not kept: the pilot refuses an attribute definition whose
				// elements are items (DATA-17: a collection of classes is a multiplicity, MIG-24). A property typed by a class with no aggregation kind is a
				// reference (MIG-25, to be decided)
				ref item seatMap : Seat [1..*] ordered;
			}
			item def Passenger {
				// [V22D.04] DATA-05: the navigable role of an association
				ref item seat : Seat [0..1];
				// [V22D.31] DATA-05: the second navigable role of DataAssociation3 (multiplicity 1, not written)
				ref item cabin : Cabin;
				attribute codes : Codes;
				ref item history : Seat [1..*] ordered;
				// [V22D.28] A property named like its type: qualified type (MIG-12, to be decided)
				attribute Priority : Data::Priority;
				// [V22D.32] DATA-05: the navigable role of the reflexive association
				ref item passenger : Passenger;
			}
			item def Hybrid :> Movie;
			// [V22D.01, V22D.21] DATA-24: final is not translated
			item def Recorded;
			// [V22D.23] DATA-28: realization of a class (created by the data transition), not translated; the report lists it
			item def Flight;
			// [V22D.23d] DATA-02: a primitive class -> attribute definition
			attribute def Airline;
			// [V22D.13] DATA-17: the collection kept, with its multiplicity; its index is not translated
			attribute def Codes :> Collections::List {
				attribute :>> elements : FlightCode [1..*] ordered nonunique;
			}
			// [V22D.22] DATA-27: a unit with no match in the standard libraries is declared (Pa and h are standard units)
			attribute 'Km/h' : MeasurementUnit;
			// [V22D.09, V22D.17] DATA-13: numeric types and string types with their bounds
			// The default value of the type is written on the properties typed by it (MIG-34); the null value is kept in the doc of the type (DATA-21)
			attribute def SeatNumber :> Natural {
				assert constraint { that >= 1 and that <= 400 }
				doc /* Null value: 0 */
				// [V22D.16] DATA-19: a data value owned by a type
				attribute firstSeat : SeatNumber = 1;
			}
			attribute def Ratio :> Real {
				assert constraint { that >= 0 and that <= 1.5 }
			}
			// [V22D.09] DATA-13: bounds that Capella excludes (both, or the minimum only)
			attribute def Tolerance :> Real {
				assert constraint { that > 0 and that < 1 }
			}
			attribute def HalfOpen :> Natural {
				assert constraint { that > 1 and that <= 5 }
			}
			// [V22D.22] DATA-27: a numeric type whose bounds have a unit that is not standard is a ScalarQuantityValue
			attribute def Speed :> ScalarQuantityValue {
				assert constraint { that >= 0 ['Km/h'] and that <= 950 ['Km/h'] }
			}
			attribute def FlightCode :> String {
				assert constraint { StringFunctions::Length(that) >= 3 and StringFunctions::Length(that) <= 6 }
				// [V22D.09] DATA-22: a pattern
				rep pattern language "regex" /* [A-Z]{2}[0-9]{1,4} */
			}
			// [V22D.02] DATA-08: a type that specializes another one
			attribute def Label :> FlightCode;
			// [V22D.10] DATA-14: a boolean type with named literals
			enum def OnOff :> Boolean {
				enum on = true;
				enum off = false;
			}
			// [V22D.08, V22D.11] DATA-12: a private type; DATA-15: an enumeration; a literal named like a reserved word (MIG-16)
			private enum def FlightPhase {
				enum taxi;
				enum climb;
				enum 'end';
			}
			// [V22D.11] DATA-15: literals with a value; the domain type UnsignedInteger becomes Natural (DATA-16)
			enum def Priority :> Natural {
				enum low = 0;
				enum normal = 1;
				enum high = 2;
			}
			// [V22D.22] DATA-27: physical quantities; the quantity of ISQ follows the unit, and the unit of a quantity with no
			// bound goes in the doc (MIG-23)
			attribute def Pressure :> PressureValue {
				doc /* Unit: Pa */
			}
			attribute def Hour :> DurationValue {
				doc /* Unit: h */
			}
			attribute def Altitude :> Integer;
			// [V22D.23d] DATA-28: realizations of a primitive class, an enumeration, a boolean type and a string type are not translated; the report lists them
			enum def Mode;
			attribute def Armed :> Boolean;
			attribute def Callsign :> String;
			// [V22D.34] DATA-08, MIG-97: an abstract enumeration, and an enumeration that generalizes it: neither the abstract flag nor the
			// generalization is written (an enum def cannot specialize another enum def and cannot be abstract); each keeps its own literals
			enum def 'Alert Level' {
				enum normal;
				enum warning;
			}
			enum def 'Cabin Alert Level' {
				enum smoke;
			}
			// [V22D.15, V22D.29] Not written: the union Variant (DATA-18), the exception Timeout and the message Ping (not translated: obsolete in Capella, MIG-27, P-31; reported)
		}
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
		}
		package Interfaces;
		package Data {
			// [V22D.23b] EI-05: a chain SA, LA, PA: an exchange item of the Physical Architecture that realizes two exchange items of the Logical Architecture
			item def 'Flight Info PA' :> ExchangeItem {
				allocation def :> Realization {
					end realized : LA::Data::'Flight Info';
					end realizing : 'Flight Info PA';
				}
				allocation def :> Realization {
					end realized : LA::Data::'Aircraft Status';
					end realizing : 'Flight Info PA';
				}
			}
		}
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
