# Robot Cell Family

A reference **product family**: one model, compiled once, holding a system of
systems, what its systems share, and each system. The names are fictional.

```text
model/
  methodology/project.sysml  the model's identity and method (the entrypoint)
  sos/arch/                  the robot cell: the system of systems, its interface
                             control documents, a functional chain across
                             systems, the clinical use cases, and what more than
                             one system needs (logical/shared.sysml)
  systems/navigation/        the navigation system
  systems/manipulation/      the robotic arm, every layer down to Realization
  systems/perception/        the perception system
```

The navigation and perception systems are skeletons, so each is one file.

**Direction of reference.** A system imports the shared package and nothing else
of the family. It never names the system of systems or another system. Only
`sos/` names the systems together.

**Shared parts.** The safety relay module comes from
[`packages/robot-platform/`](../packages/robot-platform), a package with its own
version. `memo.package.yaml` names it as a dependency, and the family does not
edit it.

**Use case scope comes from `subject`.** A clinical use case's subject is the
cell; a system use case's subject is its system. The clinical use case
`include`s the system use cases and binds each one's subject to the
constituent that carries it out.

**Interface control documents** are one `interface def` per pair of systems
that exchange something, with the port types on both ends taken from the shared
package. The cell connects the systems' ports with them.

## The robotic arm

`systems/manipulation/` has each layer in its own folder:

- context (cell operator, workpiece, perception);
- operational use case and workflow;
- eight functions under one root, with two flows;
- the logical parts (`armController`, `jointDrives`, `endEffector`, `safetyController`);
- the hardware and software trees that realize them;
- the firmware image deployed to the controller CPU;
- assurance, covering:
  - a need and requirements;
  - a hazard chain with its risk, control and verification;
  - a cybersecurity asset with a threat, a mitigation and a security requirement.

Every assurance element is scoped to the arm by a `ScopedTo` link in
`sos/arch/logical/sos.sysml`.

## Known findings

`memo validate` reports no errors. These warnings remain, and each is expected:

| Rule | Subject | Why it stays |
| --- | --- | --- |
| AR-IBD-001 | Shoulder, Elbow, Brake (in Joint Drives); Force Sensor (in End Effector); Safety Controller | Only two logical paths are wired: the arm controller's joint commands reach the wrist (through a `bind` at Joint Drives), and the controller drives the gripper. The other parts are placed but not yet connected. |
| CR-ONT-133 | Close the gripper, Report the grasp, Tag Grasp On Map | More than one function gives the item that each of them takes, and no flow says which one supplies it. |
| CR-ONT-134 | Build Occupancy Map | No interface between the sensor hub and the map engine carries the point cloud. The systems exchange it through their own ports. |
| CR-MED-032 | Collision stop test, Tampered trajectory test | No test has been run, so there is no evidence record yet. |
| CR-ONT-107 | Workpiece | The context's external system is a `System` usage without its own definition. |
| CR-ONT-112 | Map Engine, Sensor Hub, both `safetyRelay` parts | The navigation and perception systems are skeletons with no implementation tree, so nothing realizes their logical parts. |
| CR-ONT-118 | Controller memory | It realizes no logical component. |
