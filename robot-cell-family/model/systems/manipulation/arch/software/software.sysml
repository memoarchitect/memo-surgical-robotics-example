// The software that realizes the manipulator's logical parts, and the firmware
// image that deploys it to the controller.
package robot_cell_family_systems_manipulation_software {
    private import memo::*;
    private import robot_cell_family_systems_manipulation_hardware::*;

    part armSoftware : SoftwareSystem {
        @MemoIdentity { :>> label = "Arm software"; }
        part trajectoryPlanner : SoftwareComponent {
            @MemoIdentity { :>> label = "Trajectory planner"; }
        }
        part servoLoop : SoftwareComponent {
            @MemoIdentity { :>> label = "Servo loop"; }
        }
        part safetyMonitor : SoftwareComponent {
            @MemoIdentity { :>> label = "Safety monitor"; }
        }
        part gripperService : SoftwareComponent {
            @MemoIdentity { :>> label = "Gripper service"; }
        }
        part rtos : SOUPSoftwareModule {
            @MemoIdentity { :>> label = "RTOS"; }
            attribute :>> supplier = "Fictional Kernel Works";
            attribute :>> moduleKind = ModuleKind::'package';
            attribute :>> responsibility = "Schedule the controller's tasks and keep their deadlines.";
            attribute :>> safetyClass = SafetyClassKind::B;
        }
    }
    part rtos_4_2_1 : SOUPVersion {
        @MemoIdentity { :>> label = "Controller RTOS 4.2.1"; }
        attribute :>> revision = "4.2.1";
        attribute :>> knownAnomalies = "Published anomaly list for 4.2.1 reviewed; no listed anomaly can lead to a hazardous situation in the arm's use.";
    }
    #ReleaseOf dependency from rtos_4_2_1 to armSoftware::rtos;
    part controllerRtos : RuntimeEnvironment {
        @MemoIdentity { :>> label = "Controller RTOS"; }
        attribute :>> environmentKind = "RTOS";
        attribute :>> osOrRtos = "RTOS 4.2.1";
    }
    allocation : RunsOn allocate controllerRtos to controllerCpu;
    part armFirmwareImage : SoftwareDeploymentUnit {
        @MemoIdentity { :>> label = "Arm firmware image"; }
        attribute :>> unitKind = "firmware image";
        attribute :>> version = "1.0.0";
        attribute :>> integrityProtection = "Signed image, signature checked by the boot loader";
        attribute :>> installationMechanism = "Flashed over the service port at manufacture and service";
        attribute :>> status = ElementStatusKind::draft;
        attribute :>> lifecycleState = LifecycleStateKind::development;
    }
    allocation : DeployedOn allocate armFirmwareImage to controllerCpu;
    allocation : PackagedIn allocate armSoftware.trajectoryPlanner to armFirmwareImage;
    allocation : PackagedIn allocate armSoftware.servoLoop to armFirmwareImage;
    allocation : PackagedIn allocate armSoftware.safetyMonitor to armFirmwareImage;
    allocation : PackagedIn allocate armSoftware.gripperService to armFirmwareImage;
    allocation : PackagedIn allocate armSoftware.rtos to armFirmwareImage;
}
