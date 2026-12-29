// What could go wrong and how the design reduces it: three hazard chains with
// their controls. Illustrative only: this is no real risk analysis.
package memo_surgical_robot_risk {
    private import memo::*;
    private import memo_surgical_robot_requirements::*;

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
    connection : LeadsToHarm connect instrumentMovesInsidePatient to tissueInjury;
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
    connection : LeadsToHarm connect movingWithoutSight to tissueInjury;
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
    connection : LeadsToHarm connect handAtMovingArm to pinchInjury;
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
}
