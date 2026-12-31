// How the requirements and controls are checked: verification cases, the
// teleoperation test workflow and its run, and the arm hold latency analysis.
package memo_surgical_robot_verification {
    private import memo::*;
    private import ScalarValues::*;
    private import memo_surgical_robot::*;
    private import memo_surgical_robot_cybersecurity::*;
    private import memo_surgical_robot_functions::*;
    private import memo_surgical_robot_requirements::*;
    private import memo_surgical_robot_risk::*;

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
    verification unsignedCommandTest : VerificationCase {
        @MemoIdentity { :>> providedId = "SRS-VC-005"; :>> label = "Unsigned command rejection test"; }
        attribute :>> methodKind = MemoVerificationMethodKind::test;
        attribute :>> acceptanceCriteria = "Injected unsigned and replayed commands cause no arm motion and are logged.";
        attribute :>> status = ElementStatusKind::draft;
        subject verified : Base::Anything[*] = (isolatedMotionNetwork);
        objective { verify rejectUnsignedCommands; }
    }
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
        subject robot : SurgicalRobotSystem;
        in detectMs : Real = 1.8;
        in brakeEngageMs : Real = 2.4;
        calc rollup : ArmHoldLatencyCalc {
            in detectMs = ArmHoldLatencyAnalysis::detectMs;
            in brakeEngageMs = ArmHoldLatencyAnalysis::brakeEngageMs;
        }
        return totalHoldMs : Real = rollup.totalHoldMs;
    }
}
