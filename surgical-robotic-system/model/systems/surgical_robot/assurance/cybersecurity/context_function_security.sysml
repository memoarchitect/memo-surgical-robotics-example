// Where the surgical robot is used, what it does as a chain of functions, and
// how it is protected. Illustrative only: it describes no real device.
package memo_surgical_robot_context_function_security {
    private import memo::*;
    private import ScalarValues::*;
    private import memo_surgical_robot::*;

    // ─── Use environment ─────────────────────────────────────────────────
    part operatingRoomContext : UseContext {
        @MemoIdentity { :>> providedId = "SRS-CTX-001"; :>> label = "Hospital operating room"; }
        attribute :>> careSetting = "hospital operating room for minimally invasive surgery";
        attribute :>> environment = "sterile field around the patient table; console outside the field; mains power with a battery bridge";
        attribute :>> connectedUse = true;
    }

    connection surgeonToSurgicalRoboticSystem : InteractsInContext connect surgeon to surgicalRoboticSystem {
        attribute :>> contextSide = ContextSideKind::'actor';
        attribute :>> interactionLabel = "Controls instrument motion";
    }
    connection orTeamToSurgicalRoboticSystem : InteractsInContext connect orTeam to surgicalRoboticSystem {
        attribute :>> contextSide = ContextSideKind::'actor';
        attribute :>> interactionLabel = "Docks the cart and exchanges instruments";
    }
    connection operatingRoomContextToSurgicalRoboticSystem : InteractsInContext connect operatingRoomContext to surgicalRoboticSystem {
        attribute :>> contextSide = ContextSideKind::'environment';
        attribute :>> interactionLabel = "Provides the operating setting";
    }

    // ─── Functions ───────────────────────────────────────────────────────
    #FunctionalRoot dependency from SurgicalRobotSystem to teleoperateInstruments;

    action teleoperateInstruments : SystemFunction {
        @MemoIdentity { :>> providedId = "SRS-F-001"; :>> label = "Teleoperate the instruments"; }
        attribute :>> outputDescription = "Instrument tips that follow the surgeon's scaled, tremor-filtered hand motion";
        action readHandMotion : SystemFunction {
            @MemoIdentity { :>> label = "Read hand motion"; }
        }
        action scaleAndFilterMotion : SystemFunction {
            @MemoIdentity { :>> label = "Scale and filter motion"; }
        }
        action driveArmJoints : SystemFunction {
            @MemoIdentity { :>> label = "Drive the arm joints"; }
        }
        action checkJointPositions : SystemFunction {
            @MemoIdentity { :>> label = "Check joint positions independently"; }
        }
        action holdOnMismatch : SystemFunction {
            @MemoIdentity { :>> label = "Hold the arms on a mismatch"; }
        }
        action teleoperationCycle : FunctionalFlow {
            @MemoIdentity { :>> label = "Teleoperation cycle"; }
            perform action step1 : SystemFunction :> teleoperateInstruments.readHandMotion {
                @MemoIdentity { :>> label = "Read hand motion"; }
            }
            perform action step2 : SystemFunction :> teleoperateInstruments.scaleAndFilterMotion {
                @MemoIdentity { :>> label = "Scale and filter motion"; }
            }
            perform action step3 : SystemFunction :> teleoperateInstruments.driveArmJoints {
                @MemoIdentity { :>> label = "Drive the arm joints"; }
            }
            perform action step4 : SystemFunction :> teleoperateInstruments.checkJointPositions {
                @MemoIdentity { :>> label = "Check joint positions independently"; }
            }
            first start then step1;
            first step1 then step2;
            first step2 then step3;
            perform action step5 : SystemFunction :> teleoperateInstruments.holdOnMismatch {
                @MemoIdentity { :>> label = "Hold the arms on a mismatch"; }
            }
            first step3 then step4;
            first step4 then step5;
            first step5 then done;
        }
    }

    // ─── Cybersecurity ───────────────────────────────────────────────────
    part motionCommandAsset : CybersecurityAsset {
        @MemoIdentity { :>> providedId = "SRS-AST-001"; :>> label = "Motion command stream"; }
        attribute :>> assetKind = AssetKind::configuration;
        attribute :>> confidentialityNeed = SecurityNeedKind::low;
        attribute :>> integrityNeed = SecurityNeedKind::veryHigh;
        attribute :>> availabilityNeed = SecurityNeedKind::veryHigh;
        attribute :>> privacyRelevant = false;
        attribute :>> safetyRelevant = true;
    }
    part hospitalNetworkBoundary : TrustBoundary {
        @MemoIdentity { :>> providedId = "SRS-TB-001"; :>> label = "Hospital network boundary"; }
        attribute :>> boundaryType = "network";
        attribute :>> crossingConstraint = "Only video export and service logs leave the system; no motion command crosses from the hospital network.";
        attribute :>> trustAssumption = "The hospital network is untrusted.";
    }
    part commandInjectionThreat : Threat {
        @MemoIdentity { :>> providedId = "SRS-TH-001"; :>> label = "Injected motion commands"; }
        attribute :>> driverKind = "cybersecurity";
        attribute :>> threatCategory = ThreatCategoryKind::tampering;
        attribute :>> attackVector = "hospital network or service port";
        attribute :>> threatSource = "remote attacker on the hospital network";
        attribute :>> precondition = "a network path reaches the motion controller";
        attribute :>> affectedConcern = ConcernKind::cybersecurity;
    }
    part isolatedMotionNetwork : CyberMitigation {
        @MemoIdentity { :>> providedId = "SRS-CMIT-001"; :>> label = "Isolated, authenticated motion network"; }
        attribute :>> controlKind = RiskControlKind::protectiveMeasure;
        attribute :>> implementationKind = RiskControlImplementationKind::softwareDesign;
        attribute :>> verificationStatus = "planned";
        attribute :>> cyberControlKind = CyberControlKind::authentication;
        attribute :>> securityMechanism = "physically separate motion network; signed commands between console and cart";
        attribute :>> verificationExpectation = "verify the cart rejects unsigned commands and no route exists from the hospital network";
    }

    requirement rejectUnsignedCommands : SecurityRequirement {
        @MemoIdentity { :>> providedId = "SRS-SREQ-001"; :>> label = "Reject unsigned motion commands"; }
        doc /* The patient cart shall accept motion commands only when they are signed by the surgeon console. */
        attribute :>> sourceKind = RequirementSourceKind::risk;
        attribute :>> concernKind = ConcernKind::cybersecurity;
        attribute :>> status = ElementStatusKind::draft;
        attribute :>> acceptanceCriteria = "Unsigned or replayed commands are dropped, the arms hold, and the event is logged.";
        attribute :>> securityObjective = "integrity";
    }
    verification unsignedCommandTest : VerificationCase {
        @MemoIdentity { :>> providedId = "SRS-VC-005"; :>> label = "Unsigned command rejection test"; }
        attribute :>> methodKind = MemoVerificationMethodKind::test;
        attribute :>> acceptanceCriteria = "Injected unsigned and replayed commands cause no arm motion and are logged.";
        attribute :>> status = ElementStatusKind::draft;
        subject verified : Base::Anything[*] = (isolatedMotionNetwork);
        objective { verify rejectUnsignedCommands; }
    }

    connection : ThreatenedBy connect motionCommandAsset to commandInjectionThreat;
    connection : CrossesTrustBoundary connect hospitalNetworkBoundary to motionCommandAsset;
    connection : DerivesCyberRequirement connect commandInjectionThreat to rejectUnsignedCommands;
    connection : Mitigates connect isolatedMotionNetwork to commandInjectionThreat;

    // Each function is allocated to the software or hardware that performs it.
    allocate teleoperateInstruments.readHandMotion to surgicalHardware;
    allocate teleoperateInstruments.scaleAndFilterMotion to surgicalSoftware.motionControl;
    allocate teleoperateInstruments.driveArmJoints to surgicalSoftware.motionControl;
    allocate teleoperateInstruments.checkJointPositions to surgicalSoftware.safetyMonitorSw;
    allocate teleoperateInstruments.holdOnMismatch to surgicalSoftware.safetyMonitorSw;
    allocate teleoperateInstruments to surgicalSoftware;

    // Transitive verification: TestWorkflow / TestScenario -> Function -> Requirement.
    satisfy rejectUnsignedCommands by teleoperateInstruments.holdOnMismatch;

    part teleoperationVerificationSuite : TestWorkflow {
        @MemoIdentity { :>> providedId = "SRS-TWF-001"; :>> label = "Teleoperation automated verification suite"; }
        attribute :>> automated = true;
        attribute :>> testLevel = TestLevelKind::system;
        attribute :>> testEnvironment = TestEnvironmentKind::bench;
        attribute :>> trigger = "Release verification pipeline on motion-control build.";
        attribute :>> preCondition = "Patient cart and surgeon console connected on isolated motion network.";
        attribute :>> expectedResult = "Nominal teleoperation tracks hand motion within latency budget; fault/unsigned commands hold arms safely.";
        attribute :>> postCondition = "Arms parked in safe hold and MCAP joint telemetry saved.";

        action nominalTeleoperationScenario : TestScenario {
            @MemoIdentity { :>> providedId = "SRS-TSC-001"; :>> label = "Nominal teleoperation tracking scenario"; }
            attribute :>> scenarioKind = ScenarioKind::nominal;
            attribute :>> automated = true;
            attribute :>> verificationEnvironment = "Surgical robot HIL cell";
            attribute :>> stimulusSummary = "Command multi-axis hand trajectory and measure joint tracking error.";
            perform teleoperateInstruments.teleoperationCycle;
        }

        action mismatchAndUnsignedHoldScenario : TestScenario {
            @MemoIdentity { :>> providedId = "SRS-TSC-002"; :>> label = "Joint mismatch and unsigned command hold scenario"; }
            attribute :>> scenarioKind = ScenarioKind::alternate;
            attribute :>> automated = true;
            attribute :>> trigger = "Injected unsigned motion packet or joint position encoder mismatch.";
            attribute :>> expectedResult = "Safety monitor holds all arms immediately and logs the security/safety event.";
            attribute :>> verificationEnvironment = "Surgical robot HIL cell";
            perform teleoperateInstruments.holdOnMismatch;
        }
    }

    connection : ExercisesFunction connect teleoperationVerificationSuite.mismatchAndUnsignedHoldScenario to teleoperateInstruments.holdOnMismatch;

    part runTeleopHil01 : TestRun {
        @MemoIdentity { :>> providedId = "SRS-TR-001"; :>> label = "HIL run 01 — teleoperation & unsigned hold"; }
        attribute :>> verdict = VerificationCases::VerdictKind::pass;
        attribute :>> softwareVersion = "0.1.0";
        attribute :>> telemetryUri = "analysis/telemetry/teleop_hil_run01.mcap";
        attribute :>> telemetryFormat = TelemetryFormatKind::mcap;
        attribute :>> plotLayoutRef = "analysis/layouts/teleop_joint_tracking.xml";
        attribute :>> anomalySummary = "0 NaN/Inf samples; hold engaged in 4.2 ms.";
    }
    connection : ProducesEvidence connect unsignedCommandTest to runTeleopHil01;

    // Executable calculation, analysis case, and assume/require requirement
    calc def ArmHoldLatencyCalc {
        in detectMs : Real;
        in brakeEngageMs : Real;
        return totalHoldMs : Real = detectMs + brakeEngageMs;
    }

    analysis def ArmHoldLatencyAnalysis :> MemoAnalysisCase {
        @MemoIdentity { :>> providedId = "SRS-ANL-001"; :>> label = "Arm safe-hold latency rollup"; }
        in detectMs : Real = 1.8;
        in brakeEngageMs : Real = 2.4;
        calc rollup : ArmHoldLatencyCalc {
            in detectMs = ArmHoldLatencyAnalysis::detectMs;
            in brakeEngageMs = ArmHoldLatencyAnalysis::brakeEngageMs;
        }
        return totalHoldMs : Real = rollup.totalHoldMs;
    }

    requirement reqArmHoldLatencyEnvelope : Requirement {
        @MemoIdentity { :>> providedId = "SRS-REQ-ENV-01"; :>> label = "Arm safe-hold latency under active teleoperation"; }
        doc /* While teleoperation is active, joint mismatch or unsigned command shall engage arm hold within 10 ms. */
        attribute teleopActive : Boolean = true;
        attribute totalHoldMs : Real = 4.2;
        assume constraint activeTeleopEnvelope { teleopActive == true }
        require constraint holdLatencyBound { totalHoldMs <= 10.0 }
    }
}
