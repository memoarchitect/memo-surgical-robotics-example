// What the surgical robot is for, where it is used and how the OR team uses it.
// Illustrative only: it describes no real device.
package memo_surgical_robot_clinical {
    private import memo::*;
    private import memo_surgical_robot::*;

    requirement srsIntendedUse : IntendedUse {
        @MemoIdentity { :>> providedId = "SRS-IU-001"; :>> label = "Robot-assisted minimally invasive surgery"; :>> shortDescription = "Minimally invasive surgical procedures performed by a surgeon through a robot."; }
        doc /* The surgeon operates instruments and an endoscope held by robotic arms from a console beside the patient, with scaled, tremor-filtered motion and a stereo view of the surgical field. */
        attribute :>> indication = "Laparoscopic general, urological and gynaecological procedures in adults.";
        attribute :>> contraindication = "Procedures where minimally invasive access is not suitable.";
        attribute :>> patientPopulation = "Adult surgical patients.";
        attribute :>> clinicalBenefit = "Precise, stable instrument control and a magnified 3D view through small incisions.";
        attribute :>> regulatoryClassification = "Illustrative: Class II surgical system; IEC 62304 software safety class C.";
        attribute :>> operationalContext = "Hospital operating room, with the surgeon at the console and the OR team at the bedside.";
    }
    use case performRoboticProcedure : OperationalUseCase {
        @MemoIdentity { :>> providedId = "SRS-UC-001"; :>> label = "Perform a robot-assisted procedure"; }
        attribute :>> useCaseStatement = "Complete the planned procedure through small incisions with the surgeon in control throughout.";
        attribute :>> successOutcome = "The procedure is complete, instruments are out and the cart is undocked.";
        attribute :>> useCaseKind = UseCaseKind::care;
        subject :>> supportingSystem : SurgicalRobotSystem;
        actor surgeon = memo_surgical_robot::surgeon;
        actor orTeam = memo_surgical_robot::orTeam;
    }
    part surgicalProcedure : OperationalWorkflow {
        @MemoIdentity { :>> providedId = "SRS-WF-001"; :>> label = "Surgical procedure"; }
        attribute :>> preCondition = "The patient is prepared and positioned and the system has passed its self test.";
        attribute :>> postCondition = "The procedure is complete and the cart is undocked.";
        action nominalProcedure : OperativeScenario {
            @MemoIdentity { :>> label = "Nominal procedure"; }
            attribute :>> scenarioKind = ScenarioKind::nominal;
            action dockTheCart : OperativeAction {
                @MemoIdentity { :>> label = "Dock the cart"; }
                attribute :>> taskGoal = "The OR team moves the patient cart to the table and attaches the arms to the ports.";
            }
            action insertInstruments : OperativeAction {
                @MemoIdentity { :>> label = "Insert instruments"; }
                attribute :>> taskGoal = "The OR team inserts the endoscope and instruments under direct view.";
            }
            action operate : OperativeAction {
                @MemoIdentity { :>> label = "Operate"; }
                attribute :>> taskGoal = "The surgeon controls the instruments from the console while watching the 3D view.";
            }
            action exchangeAnInstrument : OperativeAction {
                @MemoIdentity { :>> label = "Exchange an instrument"; }
                attribute :>> taskGoal = "The OR team swaps an instrument while the arm holds still.";
            }
            action undockTheCart : OperativeAction {
                @MemoIdentity { :>> label = "Undock the cart"; }
                attribute :>> taskGoal = "The OR team removes the instruments and moves the cart away.";
            }
            first start then dockTheCart;
            first dockTheCart then insertInstruments;
            first insertInstruments then operate;
            first operate then exchangeAnInstrument;
            first exchangeAnInstrument then undockTheCart;
            first undockTheCart then done;
        }
        action respondToAnArmFault : OperativeScenario {
            @MemoIdentity { :>> label = "Respond to an arm fault"; }
            attribute :>> preCondition = "The safety monitor detects a fault during the procedure.";
            attribute :>> postCondition = "The arms are held still and the OR team can remove the instruments by hand.";
            attribute :>> scenarioKind = ScenarioKind::alternate;
            action holdTheArms : OperativeAction {
                @MemoIdentity { :>> label = "Hold the arms"; }
                attribute :>> taskGoal = "The system stops every joint and applies the brakes.";
            }
            action alertTheTeam : OperativeAction {
                @MemoIdentity { :>> label = "Alert the team"; }
                attribute :>> taskGoal = "The console and OR monitor show what failed and what to do next.";
            }
            action removeInstrumentsByHand : OperativeAction {
                @MemoIdentity { :>> label = "Remove instruments by hand"; }
                attribute :>> taskGoal = "The OR team releases the brakes one arm at a time and withdraws the instruments.";
            }
            first start then holdTheArms;
            first holdTheArms then alertTheTeam;
            first alertTheTeam then removeInstrumentsByHand;
            first removeInstrumentsByHand then done;
        }
    }
    connection : RealizesUseCase connect surgicalProcedure to performRoboticProcedure;
    part operatingRoomContext : UseContext {
        @MemoIdentity { :>> providedId = "SRS-CTX-001"; :>> label = "Hospital operating room"; }
        attribute :>> careSetting = "hospital operating room for minimally invasive surgery";
        attribute :>> environment = "sterile field around the patient table; console outside the field; mains power with a battery bridge";
        attribute :>> connectedUse = true;
    }
}
