# Robot Cell Family

A reference **product family**: one model, compiled once, holding a system of
systems, what its systems share, and each system. The names are fictional.

```text
model/
  methodology/project.sysml model identity and method binding (the entrypoint)
  sos/                      the robot cell: the system of systems,
                            its interface control documents, a functional chain
                            across systems, and the clinical use cases
  shared/                   signals, ports, a component and the users that more
                            than one system needs
  systems/navigation/          navigation system
  systems/manipulation/     the robotic arm, every layer down to Realization
  systems/perception/        signal perception system
```

**Direction of reference.** A system imports `shared/` and nothing else of the
family; it never names the system of systems or another system. Only `sos/`
names the systems together.

**Use case scope comes from `subject`.** A clinical use case's subject is the
cell; a system use case's subject is its system. The clinical use case
`include`s the system use cases and binds each one's subject to the
constituent that carries it out.

**Interface control documents** are one `interface def` per pair of systems
that exchange something, with the port types on both ends taken from
`shared/`. The cell connects the systems' ports with them.

This is the skeleton (milestone M0 of the product-family plan). Features,
markets, release records, regulated devices, imported requirements and a
shared platform package are added by later milestones.

## The robotic arm

`systems/manipulation/` is grown through MEMO Architect, with no hand edit, layer by layer:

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

Every assurance element is scoped to the arm by a `ScopedTo` link in `sos/sos.sysml`.

## Known findings

`memo validate` reports no errors. These warnings remain, and each is expected:

| Rule | Subject | Why it stays |
| --- | --- | --- |
| AR-IBD-001 | Shoulder, Elbow, Brake (in Joint Drives); Force Sensor (in End Effector); Safety Controller | Only two logical paths are wired: the arm controller's joint commands reach the wrist (through a `bind` at Joint Drives), and the controller drives the gripper. The other parts are placed but not yet connected. |
| CR-MED-032 | Collision stop test, Tampered trajectory test | No test has been run, so there is no evidence record yet. |
| CR-ONT-107 | Workpiece | The context's external system is a bare `System` usage. The board row "Context creates a bare System usage" covers it. For the same reason it belongs to no workspace, and the context step stays open. |
| CR-ONT-112 | Map Engine, Sensor Hub, both `safetyRelay` parts | The navigation and perception systems are skeletons with no implementation tree, so nothing realizes their logical parts. |
