// The system of systems: the robot cell, three independently
// developed and released systems working together for a procedure none of
// them performs alone. Only this level names the systems together.
package robot_cell_family_sos {
    private import memo::*;
    private import robot_cell_family_sos_icds::*;
    private import robot_cell_family_systems_navigation_navigation_system::*;
    private import robot_cell_family_systems_manipulation_manipulation_system::*;
    private import robot_cell_family_systems_perception_perception_system::*;

    part def RoboticCell specializes SystemOfSystems {
        @MemoIdentity { :>> providedId = "RCF-SOS-001"; :>> label = "Robot Cell"; }
        attribute :>> systemBoundaryDescription = "The navigation, manipulation and perception systems as used together in one workcell.";
        attribute :>> constituentOwnership = "Each system is developed, released and approved on its own; the cell is the validated configuration of system releases.";

        part navigation : NavigationSystem :> constituentSystem;
        part manipulation : ManipulatorSystem :> constituentSystem;
        part perception : PerceptionSystem :> constituentSystem;

        interface pointCloudFeed : PerceptionToNavigationIcd
            connect perception.pPointCloudOut to navigation.pPointCloudIn;
        interface graspEventFeed : ManipulationToNavigationIcd
            connect manipulation.pGraspEventOut to navigation.pGraspEventIn;
        connection cellOperatorToManipulation : InteractsInContext connect robot_cell_family_shared::cellOperator to manipulation {
            attribute :>> contextSide = ContextSideKind::'actor';
            attribute :>> interactionLabel = "Operates the manipulator";
        }
        connection perceptionToManipulation : InteractsInContext connect perception to manipulation {
            attribute :>> contextSide = ContextSideKind::'externalSystem';
            attribute :>> interactionLabel = "Provides workpiece observations";
        }
        connection workpieceToManipulation : InteractsInContext connect workpiece to manipulation {
            attribute :>> contextSide = ContextSideKind::'externalSystem';
            attribute :>> interactionLabel = "Receives the grasp";
        }
        connection handlePartsSafelyToManipulation : ScopedTo connect handlePartsSafely to manipulation;
        connection stopOnCollisionToManipulation : ScopedTo connect stopOnCollision to manipulation;
        connection keepControlTaskDeadlinesToManipulation : ScopedTo connect keepControlTaskDeadlines to manipulation;
        connection movingArmStrikesAPersonToManipulation : ScopedTo connect movingArmStrikesAPerson to manipulation;
        connection collisionNotDetectedToManipulation : ScopedTo connect collisionNotDetected to manipulation;
        connection personInsideTheArmSReachWhileItMovesToManipulation : ScopedTo connect personInsideTheArmSReachWhileItMoves to manipulation;
        connection crushOrImpactInjuryToManipulation : ScopedTo connect crushOrImpactInjury to manipulation;
        connection safeStopOnCollisionToManipulation : ScopedTo connect safeStopOnCollision to manipulation;
        connection armStrikeInjuryRiskToManipulation : ScopedTo connect armStrikeInjuryRisk to manipulation;
        connection collisionStopTestToManipulation : ScopedTo connect collisionStopTest to manipulation;
        connection trajectoryToManipulation : ScopedTo connect trajectory to manipulation;
        connection tamperedTrajectoryToManipulation : ScopedTo connect tamperedTrajectory to manipulation;
        connection signedTrajectoryUploadToManipulation : ScopedTo connect signedTrajectoryUpload to manipulation;
        connection rejectUnsignedTrajectoriesToManipulation : ScopedTo connect rejectUnsignedTrajectories to manipulation;
        connection tamperedTrajectoryTestToManipulation : ScopedTo connect tamperedTrajectoryTest to manipulation;
        connection cellRiskMatrixToManipulation : ScopedTo connect cellRiskMatrix to manipulation;
    }

    part robotCell : RoboticCell {
        @MemoIdentity { :>> providedId = "RCF-SOS-002"; :>> label = "Robot Cell"; }
    }
    part workpiece : System {
        @MemoIdentity { :>> label = "Workpiece"; }
    }

    view manipulationContext : MemoContextView {
        @MemoIdentity { :>> label = "Manipulator context"; }
        expose RoboticCell::manipulation;
        expose RoboticCell::perception;
        expose robot_cell_family_shared::cellOperator;
        expose workpiece;
        ref :>> subjectElement = robotCell.manipulation;
        attribute :>> autoPopulate = false;
        part :>> selectionQuery {
            attribute :>> includeRelationshipKinds = ("InteractsInContext");
        }
        ref :>> viewpointDefinition = contextViewpoint;
    }

    view cellStructure : MemoInternalBlockView {
        @MemoIdentity { :>> label = "Robot cell constituents"; :>> shortDescription = "Perception sends point clouds to navigation. The manipulator reports each grasp so navigation can mark it on the map."; }
        expose RoboticCell::**;
        attribute :>> autoPopulate = false;
        part :>> selectionQuery {
            attribute :>> includeRelationshipKinds = ("Composes", "Interface");
        }
        ref :>> viewpointDefinition = logicalArchitectureViewpoint;
    }
}
