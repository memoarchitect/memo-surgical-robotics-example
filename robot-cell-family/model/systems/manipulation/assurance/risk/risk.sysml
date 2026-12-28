// A hazard chain of the manipulator, with its risk and its control.
package robot_cell_family_systems_manipulation_risk {
    private import memo::*;
    private import robot_cell_family_systems_manipulation_requirements::*;

    item movingArmStrikesAPerson : Hazard {
        @MemoIdentity { :>> label = "Moving arm strikes a person"; }
        attribute :>> hazardType = HazardTypeKind::energyExposure;
        attribute :>> severity = SeverityKind::serious;
        attribute :>> foreseeable = true;
        attribute :>> status = ElementStatusKind::draft;
    }
    item collisionNotDetected : HazardCause {
        @MemoIdentity { :>> label = "Collision not detected"; }
        attribute :>> causeSource = CauseSourceKind::software;
        attribute :>> contributingFactors = "Force threshold set too high; force sensor drift";
        attribute :>> status = ElementStatusKind::draft;
    }
    item personInsideTheArmSReachWhileItMoves : HazardousSituation {
        @MemoIdentity { :>> label = "Person inside the arm's reach while it moves"; }
        attribute :>> exposedPersons = "Cell operator, maintenance staff";
        attribute :>> operatingCondition = "Automatic pick-and-place cycle running";
        attribute :>> probabilityOfOccurrence = ProbabilityKind::remote;
        attribute :>> status = ElementStatusKind::draft;
    }
    item crushOrImpactInjury : Harm {
        @MemoIdentity { :>> label = "Crush or impact injury"; }
        attribute :>> clinicalImpact = "Bruising to fracture of the hand or arm";
        attribute :>> reversibility = "Usually reversible";
        attribute :>> severity = SeverityKind::serious;
        attribute :>> status = ElementStatusKind::draft;
    }
    connection movingArmStrikesAPersonToPersonInsideTheArmSReachWhileItMoves : TracesRisk connect movingArmStrikesAPerson to personInsideTheArmSReachWhileItMoves;
    connection collisionNotDetectedToMovingArmStrikesAPerson : TracesRisk connect collisionNotDetected to movingArmStrikesAPerson;
    connection movingArmStrikesAPersonToStopOnCollision : DerivesFrom connect movingArmStrikesAPerson to stopOnCollision;
    connection personInsideTheArmSReachWhileItMovesToCrushOrImpactInjury : LeadsToHarm connect personInsideTheArmSReachWhileItMoves to crushOrImpactInjury;
    part safeStopOnCollision : RiskControlMeasure {
        @MemoIdentity { :>> label = "Safe stop on collision"; }
        attribute :>> controlKind = RiskControlKind::protectiveMeasure;
        attribute :>> implementationKind = RiskControlImplementationKind::softwareDesign;
        attribute :>> verificationStatus = "planned";
        attribute :>> status = ElementStatusKind::draft;
        attribute :>> lifecycleState = LifecycleStateKind::development;
    }
    connection safeStopOnCollisionToMovingArmStrikesAPerson : Mitigates connect safeStopOnCollision to movingArmStrikesAPerson;
    part armStrikeInjuryRisk : Risk {
        @MemoIdentity { :>> label = "Arm strike injury risk"; }
        attribute :>> probabilityEstimate = ProbabilityKind::remote;
        attribute :>> severityEstimate = SeverityKind::serious;
        attribute :>> riskLevel = CriticalityKind::medium;
        attribute :>> acceptability = RiskAcceptabilityKind::alarp;
        attribute :>> estimationBasis = "Expert judgement against the cell risk matrix";
        attribute :>> analysisContext = "Automatic cycle with a person inside the arm's reach";
        attribute :>> status = ElementStatusKind::draft;
        attribute :>> lifecycleState = LifecycleStateKind::development;
    }
    part cellRiskMatrix : RiskMatrix {
        @MemoIdentity { :>> label = "Cell risk matrix"; }
        attribute :>> probabilityScaleDefinition = "Six levels, incredible to frequent";
        attribute :>> severityScaleDefinition = "Five levels, negligible to catastrophic";
        attribute :>> riskLevelMapping = "Probability by severity grid gives low, medium or high";
        attribute :>> acceptabilityThresholds = "Low acceptable; medium reduced as far as possible; high unacceptable";
        attribute :>> status = ElementStatusKind::draft;
        attribute :>> lifecycleState = LifecycleStateKind::development;
    }
    connection armStrikeInjuryRiskToCellRiskMatrix : AssessedAgainst connect armStrikeInjuryRisk to cellRiskMatrix;
    connection armStrikeInjuryRiskToCrushOrImpactInjury : EstimatedFor connect armStrikeInjuryRisk to crushOrImpactInjury;
}
