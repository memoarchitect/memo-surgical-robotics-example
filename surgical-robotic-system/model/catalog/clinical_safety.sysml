// Surgical robotic system: what it is for, how the OR team uses it, what could
// go wrong, how the design reduces it and how that is checked. Illustrative
// only: it describes no real device and no real risk analysis.
package memo_surgical_robot_clinical_safety {
    private import memo::*;
    private import memo_surgical_robot::*;

    // ─── Intended use ────────────────────────────────────────────────────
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

    // ─── Clinical workflow ───────────────────────────────────────────────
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
        action nominalProcedure : OperativeScenario {
            @MemoIdentity { :>> label = "Nominal procedure"; }
            attribute :>> preCondition = "The patient is prepared and positioned and the system has passed its self test.";
            attribute :>> postCondition = "The procedure is complete and the cart is undocked.";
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

    // ─── Requirements ────────────────────────────────────────────────────
    requirement surgeonInControl : Need {
        @MemoIdentity { :>> providedId = "SRS-NEED-001"; :>> label = "Surgeon stays in control"; }
        attribute :>> needKind = NeedKind::user;
        attribute :>> needSource = "Surgeon";
        attribute :>> priority = "high";
        attribute :>> status = ElementStatusKind::draft;
        doc /* Instruments move only when, and as, the surgeon commands. */
    }
    requirement gentleTissueHandling : Need {
        @MemoIdentity { :>> providedId = "SRS-NEED-002"; :>> label = "Handle tissue gently"; }
        attribute :>> needKind = NeedKind::user;
        attribute :>> needSource = "Surgeon";
        attribute :>> priority = "high";
        attribute :>> status = ElementStatusKind::draft;
        doc /* Instruments never grip or press tissue harder than the surgeon intends. */
    }
    requirement stopOnPositionMismatch : Requirement {
        @MemoIdentity { :>> providedId = "SRS-REQ-001"; :>> label = "Stop on position mismatch"; }
        attribute :>> requirementType = RequirementTypeKind::system;
        attribute :>> sourceKind = RequirementSourceKind::risk;
        attribute :>> concernKind = ConcernKind::safety;
        attribute :>> notation = RequirementNotationKind::ears;
        attribute :>> earsPattern = EarsPatternKind::unwantedBehavior;
        attribute :>> obligation = ObligationKind::shall;
        attribute :>> conditionClause = "If commanded and measured joint positions differ by more than the set limit";
        attribute :>> systemResponse = "stop every joint and apply the brakes within 50 ms";
        attribute :>> acceptanceCriteria = "An injected mismatch brings every joint to rest with brakes applied within 50 ms.";
        attribute :>> status = ElementStatusKind::draft;
        doc /* If commanded and measured joint positions differ by more than the set limit, the system shall stop every joint and apply the brakes within 50 ms. */
    }
    requirement holdOnVideoLoss : Requirement {
        @MemoIdentity { :>> providedId = "SRS-REQ-002"; :>> label = "Hold instruments on video loss"; }
        attribute :>> requirementType = RequirementTypeKind::system;
        attribute :>> sourceKind = RequirementSourceKind::risk;
        attribute :>> concernKind = ConcernKind::safety;
        attribute :>> notation = RequirementNotationKind::ears;
        attribute :>> earsPattern = EarsPatternKind::unwantedBehavior;
        attribute :>> obligation = ObligationKind::shall;
        attribute :>> conditionClause = "If the stereo video stops or freezes";
        attribute :>> systemResponse = "hold every instrument still and tell the surgeon";
        attribute :>> acceptanceCriteria = "A frozen video feed stops instrument motion within 100 ms and shows a message.";
        attribute :>> status = ElementStatusKind::draft;
        doc /* If the stereo video stops or freezes, the system shall hold every instrument still and tell the surgeon. */
    }
    requirement moveOnlyWithHeadIn : Requirement {
        @MemoIdentity { :>> providedId = "SRS-REQ-003"; :>> label = "Move only with the surgeon's head in the viewer"; }
        attribute :>> requirementType = RequirementTypeKind::system;
        attribute :>> sourceKind = RequirementSourceKind::stakeholderNeed;
        attribute :>> concernKind = ConcernKind::safety;
        attribute :>> notation = RequirementNotationKind::ears;
        attribute :>> earsPattern = EarsPatternKind::stateDriven;
        attribute :>> obligation = ObligationKind::shall;
        attribute :>> conditionClause = "While the surgeon's head is not detected in the viewer";
        attribute :>> systemResponse = "ignore hand controller motion";
        attribute :>> acceptanceCriteria = "With the head sensor clear, hand motion produces no instrument motion.";
        attribute :>> status = ElementStatusKind::draft;
        doc /* While the surgeon's head is not detected in the viewer, the system shall ignore hand controller motion. */
    }
    requirement lockArmDuringExchange : Requirement {
        @MemoIdentity { :>> providedId = "SRS-REQ-004"; :>> label = "Lock the arm during instrument exchange"; }
        attribute :>> requirementType = RequirementTypeKind::system;
        attribute :>> sourceKind = RequirementSourceKind::risk;
        attribute :>> concernKind = ConcernKind::safety;
        attribute :>> notation = RequirementNotationKind::ears;
        attribute :>> earsPattern = EarsPatternKind::stateDriven;
        attribute :>> obligation = ObligationKind::shall;
        attribute :>> conditionClause = "While an instrument is being exchanged";
        attribute :>> systemResponse = "keep that arm locked";
        attribute :>> acceptanceCriteria = "During an exchange the arm does not move under any command.";
        attribute :>> status = ElementStatusKind::draft;
        doc /* While an instrument is being exchanged, the system shall keep that arm locked. */
    }
    requirement limitTipForce : Requirement {
        @MemoIdentity { :>> providedId = "SRS-REQ-005"; :>> label = "Limit instrument tip force"; }
        attribute :>> requirementType = RequirementTypeKind::system;
        attribute :>> sourceKind = RequirementSourceKind::risk;
        attribute :>> concernKind = ConcernKind::safety;
        attribute :>> notation = RequirementNotationKind::ears;
        attribute :>> earsPattern = EarsPatternKind::ubiquitous;
        attribute :>> obligation = ObligationKind::shall;
        attribute :>> systemResponse = "limit grip force at the instrument tip to the instrument's rated force";
        attribute :>> acceptanceCriteria = "Measured tip force never exceeds the rated force on a test fixture.";
        attribute :>> status = ElementStatusKind::draft;
        doc /* The system shall limit grip force at the instrument tip to the instrument's rated force. */
    }
    connection : DerivesFrom connect surgeonInControl to stopOnPositionMismatch;
    connection : DerivesFrom connect surgeonInControl to moveOnlyWithHeadIn;
    connection : DerivesFrom connect gentleTissueHandling to limitTipForce;
    connection : HeldBy connect surgeonInControl to surgeon;
    connection : HeldBy connect gentleTissueHandling to surgeon;
    satisfy stopOnPositionMismatch by surgicalRoboticSystem.computeAndSoftware.safetyMonitor;
    satisfy holdOnVideoLoss by surgicalRoboticSystem.computeAndSoftware.motionSoftware;
    satisfy moveOnlyWithHeadIn by surgicalRoboticSystem.surgicalConsole.viewer3d;
    satisfy lockArmDuringExchange by surgicalRoboticSystem.patientCart.instrumentExchangeInterlock;
    satisfy limitTipForce by surgicalRoboticSystem.patientCart.instruments;

    // ─── Risk: unintended instrument motion ──────────────────────────────
    item unintendedMotion : Hazard {
        @MemoIdentity { :>> providedId = "SRS-HZ-001"; :>> label = "Unintended instrument motion"; }
        attribute :>> hazardType = HazardTypeKind::energyExposure;
        attribute :>> severity = SeverityKind::critical;
        attribute :>> foreseeable = true;
        attribute :>> status = ElementStatusKind::draft;
        doc /* An instrument moves when the surgeon did not command it, or further than commanded. */
    }
    item jointDriveRunaway : HazardCause {
        @MemoIdentity { :>> providedId = "SRS-HC-001"; :>> label = "Joint drive runaway"; }
        attribute :>> causeSource = CauseSourceKind::hardware;
        attribute :>> contributingFactors = "Motor driver fault; encoder failure";
        attribute :>> status = ElementStatusKind::draft;
    }
    item handMovedWithHeadOut : HazardCause {
        @MemoIdentity { :>> providedId = "SRS-HC-002"; :>> label = "Hand controller moved while the surgeon looks away"; }
        attribute :>> causeSource = CauseSourceKind::usageCause;
        attribute :>> contributingFactors = "Surgeon turns to talk to the team with a hand on the controller";
        attribute :>> status = ElementStatusKind::draft;
    }
    item instrumentMovesInsidePatient : HazardousSituation {
        @MemoIdentity { :>> providedId = "SRS-HS-001"; :>> label = "Instrument moves unexpectedly inside the patient"; }
        attribute :>> exposedPersons = "Patient";
        attribute :>> operatingCondition = "Instruments inserted, arms enabled";
        attribute :>> probabilityOfOccurrence = ProbabilityKind::remote;
        attribute :>> status = ElementStatusKind::draft;
    }
    item tissueInjury : Harm {
        @MemoIdentity { :>> providedId = "SRS-HM-001"; :>> label = "Tissue or organ injury"; }
        attribute :>> clinicalImpact = "Laceration or perforation needing repair";
        attribute :>> reversibility = "Reversible with intervention";
        attribute :>> severity = SeverityKind::critical;
        attribute :>> status = ElementStatusKind::draft;
    }
    connection : TracesRisk connect jointDriveRunaway to unintendedMotion;
    connection : TracesRisk connect handMovedWithHeadOut to unintendedMotion;
    connection : TracesRisk connect unintendedMotion to instrumentMovesInsidePatient;
    connection : TracesRisk connect instrumentMovesInsidePatient to tissueInjury;
    connection : DerivesFrom connect unintendedMotion to stopOnPositionMismatch;
    connection : DerivesFrom connect unintendedMotion to moveOnlyWithHeadIn;
    part independentPositionMonitor : RiskControlMeasure {
        @MemoIdentity { :>> providedId = "SRS-RC-001"; :>> label = "Independent position monitor"; }
        attribute :>> controlKind = RiskControlKind::protectiveMeasure;
        attribute :>> implementationKind = RiskControlImplementationKind::softwareDesign;
        attribute :>> verificationStatus = "planned";
        attribute :>> status = ElementStatusKind::draft;
        attribute :>> lifecycleState = LifecycleStateKind::development;
        doc /* A separate safety monitor compares commanded and measured joint positions and stops the arms on a mismatch. */
    }
    part headPresenceInterlock : RiskControlMeasure {
        @MemoIdentity { :>> providedId = "SRS-RC-002"; :>> label = "Head presence interlock"; }
        attribute :>> controlKind = RiskControlKind::interlock;
        attribute :>> implementationKind = RiskControlImplementationKind::softwareDesign;
        attribute :>> verificationStatus = "planned";
        attribute :>> status = ElementStatusKind::draft;
        attribute :>> lifecycleState = LifecycleStateKind::development;
        doc /* Hand motion moves instruments only while the viewer senses the surgeon's head. */
    }
    connection : Mitigates connect independentPositionMonitor to unintendedMotion;
    connection : Mitigates connect headPresenceInterlock to unintendedMotion;

    // ─── Risk: loss of the surgical view ─────────────────────────────────
    item lossOfView : Hazard {
        @MemoIdentity { :>> providedId = "SRS-HZ-002"; :>> label = "Loss of the surgical view during motion"; }
        attribute :>> hazardType = HazardTypeKind::informationError;
        attribute :>> severity = SeverityKind::serious;
        attribute :>> foreseeable = true;
        attribute :>> status = ElementStatusKind::draft;
        doc /* The surgeon keeps moving instruments while the image is frozen or missing. */
    }
    item videoPipelineFreeze : HazardCause {
        @MemoIdentity { :>> providedId = "SRS-HC-003"; :>> label = "Video pipeline freezes"; }
        attribute :>> causeSource = CauseSourceKind::software;
        attribute :>> contributingFactors = "Image processor overload; camera cable fault";
        attribute :>> status = ElementStatusKind::draft;
    }
    item movingWithoutSight : HazardousSituation {
        @MemoIdentity { :>> providedId = "SRS-HS-002"; :>> label = "Surgeon moves instruments without a live view"; }
        attribute :>> exposedPersons = "Patient";
        attribute :>> operatingCondition = "Instruments inserted, video frozen";
        attribute :>> probabilityOfOccurrence = ProbabilityKind::remote;
        attribute :>> status = ElementStatusKind::draft;
    }
    connection : TracesRisk connect videoPipelineFreeze to lossOfView;
    connection : TracesRisk connect lossOfView to movingWithoutSight;
    connection : TracesRisk connect movingWithoutSight to tissueInjury;
    connection : DerivesFrom connect lossOfView to holdOnVideoLoss;
    part videoWatchdog : RiskControlMeasure {
        @MemoIdentity { :>> providedId = "SRS-RC-003"; :>> label = "Video watchdog hold"; }
        attribute :>> controlKind = RiskControlKind::protectiveMeasure;
        attribute :>> implementationKind = RiskControlImplementationKind::softwareDesign;
        attribute :>> verificationStatus = "planned";
        attribute :>> status = ElementStatusKind::draft;
        attribute :>> lifecycleState = LifecycleStateKind::development;
        doc /* Motion software holds the instruments when the video status reports a stale or missing frame. */
    }
    connection : Mitigates connect videoWatchdog to lossOfView;

    // ─── Risk: arm moves during instrument exchange ──────────────────────
    item motionDuringExchange : Hazard {
        @MemoIdentity { :>> providedId = "SRS-HZ-003"; :>> label = "Arm moves during instrument exchange"; }
        attribute :>> hazardType = HazardTypeKind::energyExposure;
        attribute :>> severity = SeverityKind::serious;
        attribute :>> foreseeable = true;
        attribute :>> status = ElementStatusKind::draft;
        doc /* An arm moves while a team member's hand is at the instrument. */
    }
    item exchangeNotSensed : HazardCause {
        @MemoIdentity { :>> providedId = "SRS-HC-004"; :>> label = "Instrument removal not sensed"; }
        attribute :>> causeSource = CauseSourceKind::hardware;
        attribute :>> contributingFactors = "Worn instrument latch";
        attribute :>> status = ElementStatusKind::draft;
    }
    item handAtMovingArm : HazardousSituation {
        @MemoIdentity { :>> providedId = "SRS-HS-003"; :>> label = "Team member's hand at a moving arm"; }
        attribute :>> exposedPersons = "OR team";
        attribute :>> operatingCondition = "Instrument exchange in progress";
        attribute :>> probabilityOfOccurrence = ProbabilityKind::remote;
        attribute :>> status = ElementStatusKind::draft;
    }
    item pinchInjury : Harm {
        @MemoIdentity { :>> providedId = "SRS-HM-002"; :>> label = "Pinch or impact injury to staff"; }
        attribute :>> clinicalImpact = "Bruising of the hand or arm";
        attribute :>> reversibility = "Usually reversible";
        attribute :>> severity = SeverityKind::serious;
        attribute :>> status = ElementStatusKind::draft;
    }
    connection : TracesRisk connect exchangeNotSensed to motionDuringExchange;
    connection : TracesRisk connect motionDuringExchange to handAtMovingArm;
    connection : TracesRisk connect handAtMovingArm to pinchInjury;
    connection : DerivesFrom connect motionDuringExchange to lockArmDuringExchange;
    part exchangeInterlock : RiskControlMeasure {
        @MemoIdentity { :>> providedId = "SRS-RC-004"; :>> label = "Instrument exchange interlock"; }
        attribute :>> controlKind = RiskControlKind::interlock;
        attribute :>> implementationKind = RiskControlImplementationKind::softwareDesign;
        attribute :>> verificationStatus = "planned";
        attribute :>> status = ElementStatusKind::draft;
        attribute :>> lifecycleState = LifecycleStateKind::development;
        doc /* The arm stays locked from instrument release until a new instrument is seated. */
    }
    connection : Mitigates connect exchangeInterlock to motionDuringExchange;

    // ─── Verification ────────────────────────────────────────────────────
    verification positionMismatchTest : VerificationCase {
        @MemoIdentity { :>> providedId = "SRS-VC-001"; :>> label = "Position mismatch stop test"; }
        attribute :>> methodKind = MemoVerificationMethodKind::test;
        attribute :>> acceptanceCriteria = "Every joint at rest with brakes applied within 50 ms of an injected mismatch.";
        attribute :>> status = ElementStatusKind::draft;
        subject verified : Base::Anything[*] = (independentPositionMonitor);
        objective { verify stopOnPositionMismatch; }
    }
    verification videoFreezeTest : VerificationCase {
        @MemoIdentity { :>> providedId = "SRS-VC-002"; :>> label = "Video freeze hold test"; }
        attribute :>> methodKind = MemoVerificationMethodKind::test;
        attribute :>> acceptanceCriteria = "Instrument motion stops within 100 ms of a frozen frame and a message shows.";
        attribute :>> status = ElementStatusKind::draft;
        subject verified : Base::Anything[*] = (videoWatchdog);
        objective { verify holdOnVideoLoss; }
    }
    verification headSensorTest : VerificationCase {
        @MemoIdentity { :>> providedId = "SRS-VC-003"; :>> label = "Head sensor interlock test"; }
        attribute :>> methodKind = MemoVerificationMethodKind::test;
        attribute :>> acceptanceCriteria = "No instrument motion from hand input with the head sensor clear.";
        attribute :>> status = ElementStatusKind::draft;
        subject verified : Base::Anything[*] = (headPresenceInterlock);
        objective { verify moveOnlyWithHeadIn; }
    }
    verification exchangeLockInspection : VerificationCase {
        @MemoIdentity { :>> providedId = "SRS-VC-004"; :>> label = "Exchange lock test"; }
        attribute :>> methodKind = MemoVerificationMethodKind::test;
        attribute :>> acceptanceCriteria = "The arm does not move under any command during an exchange.";
        attribute :>> status = ElementStatusKind::draft;
        subject verified : Base::Anything[*] = (exchangeInterlock);
        objective { verify lockArmDuringExchange; }
    }
}
