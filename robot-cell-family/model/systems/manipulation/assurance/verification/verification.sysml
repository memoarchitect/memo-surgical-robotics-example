// The verification cases for the manipulator's requirements and controls.
package robot_cell_family_systems_manipulation_verification {
    private import memo::*;
    private import robot_cell_family_systems_manipulation_cybersecurity::*;
    private import robot_cell_family_systems_manipulation_requirements::*;
    private import robot_cell_family_systems_manipulation_risk::*;

    verification collisionStopTest : VerificationCase {
        @MemoIdentity { :>> label = "Collision stop test"; }
        attribute :>> methodKind = MemoVerificationMethodKind::test;
        attribute :>> acceptanceCriteria = "A simulated collision at full speed brings every joint to rest with the brake held.";
        attribute :>> status = ElementStatusKind::draft;
        subject verified : Base::Anything[*] = (safeStopOnCollision);
        objective { verify stopOnCollision; }
    }
    verification tamperedTrajectoryTest : VerificationCase {
        @MemoIdentity { :>> label = "Tampered trajectory test"; }
        attribute :>> methodKind = MemoVerificationMethodKind::test;
        attribute :>> acceptanceCriteria = "A trajectory with an altered or missing signature is rejected and the arm does not move.";
        attribute :>> status = ElementStatusKind::draft;
        subject verified : Base::Anything[*] = (signedTrajectoryUpload);
        objective { verify rejectUnsignedTrajectories; }
    }
}
