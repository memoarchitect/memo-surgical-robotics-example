package memo_surgical_robot_book {
    private import memo_viewpoints_definitions_layout::*;
    private import memo::*;
    private import memo_surgical_robot::*;
    private import memo_viewpoints_stakeholders_concerns::*;

    // The book: an architecture description of the surgical robot, in the
    // sense of ISO/IEC/IEEE 42010. Each viewpoint names who it is written for
    // and the concerns it frames, and is a chapter (in explorerOrder); each view
    // that conforms to it is a section (in the order written here). A view's
    // selection query says what the section covers; its presentation kind and
    // view kind say how it is drawn.
    part architectureDescription : MemoViewpointCategory {
        @MemoIdentity { :>> providedId = "SRS-VPC-001"; :>> label = "Architecture description"; }
        attribute :>> idPrefix = "SRS-VP";
        attribute :>> order = 1;
    }


    // ─── Concerns ──────────────────────────────────────────────────────────
    // What the stakeholders of this system need the architecture to answer,
    // in the system's own terms. Each is a kind of concern from the MEMO
    // catalog, held by the engineering roles who answer for it.
    concern surgeonInControl : ClinicalConcern {
        @MemoIdentity { :>> providedId = "SRS-CON-01"; :>> label = "The surgeon stays in control"; }
        doc /* Every instrument motion comes from the surgeon's hands at the console, and motion stops when the surgeon looks away from the viewer. */
        ref :>> memoStakeholders = (clinicalEngineer, usabilityEngineer);
    }
    concern noUnintendedMotion : SafetyConcern {
        @MemoIdentity { :>> providedId = "SRS-CON-02"; :>> label = "No unintended motion"; }
        doc /* No single fault moves an instrument or an arm: a channel independent of motion control watches every joint and holds the arms on a mismatch. */
        ref :>> memoStakeholders = (safetyEngineer, systemArchitect);
    }
    concern liveViewDuringMotion : SafetyConcern {
        @MemoIdentity { :>> providedId = "SRS-CON-03"; :>> label = "Never move without a live view"; }
        doc /* The surgeon never moves instruments inside the patient without a live view: a frozen or lost image holds the instruments. */
        ref :>> memoStakeholders = (safetyEngineer, clinicalEngineer);
    }
    concern commandIntegrity : CybersecurityConcern {
        @MemoIdentity { :>> providedId = "SRS-CON-04"; :>> label = "Motion commands come only from the console"; }
        doc /* A motion command is accepted only from the console, unaltered; nothing on the hospital network can move the robot. */
        ref :>> memoStakeholders = (securityEngineer);
    }
    concern interfacesDeclared : InteroperabilityConcern {
        @MemoIdentity { :>> providedId = "SRS-CON-05"; :>> label = "Every exchange is a declared interface"; }
        doc /* Every exchange between components is a declared interface with a direction, so subsystems built by different teams fit together. */
        ref :>> memoStakeholders = (systemArchitect, softwareArchitect, hardwareEngineer);
    }
    concern designIsBuilt : RegulatoryConcern {
        @MemoIdentity { :>> providedId = "SRS-CON-06"; :>> label = "The design is built as described"; }
        doc /* Every function is allocated to something that is built, and every logical component is realized in hardware or software, so the architecture described is the one delivered. */
        ref :>> memoStakeholders = (systemArchitect, softwareArchitect, hardwareEngineer);
    }
    concern traceability : RegulatoryConcern {
        @MemoIdentity { :>> providedId = "SRS-CON-07"; :>> label = "Every requirement is traced"; }
        doc /* Every requirement traces to the need or hazard it comes from, the design element that meets it, and the test that checks it. */
        ref :>> memoStakeholders = (regulatoryEngineer, verificationEngineer);
    }
    concern intendedUseStated : RegulatoryConcern {
        @MemoIdentity { :>> providedId = "SRS-CON-08"; :>> label = "Intended use is stated"; }
        doc /* What the device is for, for whom and where is stated once, and the design stays inside it. */
        ref :>> memoStakeholders = (regulatoryEngineer, clinicalEngineer);
    }

    viewpoint systemContextViewpoint : MemoViewpoint {
        @MemoIdentity { :>> providedId = "SRS-VP-CTX"; :>> label = "System context"; :>> shortDescription = "What the system is, who uses it, where, and what lies outside its boundary."; }
        doc /* The surgical robot sits in the operating room between the surgeon at the console and the OR team at the bedside. This chapter draws its boundary and names the people and places around it. */
        attribute :>> purpose = "What the system is, who uses it, where, and what lies outside its boundary.";
        ref :>> memoStakeholders = (clinicalEngineer, regulatoryEngineer, systemArchitect);
        ref :>> framedConcerns = (intendedUseStated, surgeonInControl);
        attribute :>> group = "architectureDescription";
        attribute :>> explorerOrder = 1;
    }
    view systemBoundaryView : MemoDiagramView {
        @MemoIdentity { :>> providedId = "SRS-VW-CTX-01"; :>> label = "System boundary"; :>> shortDescription = "Who and what is outside the boundary, and what is inside it."; }
        attribute :>> viewKind = DiagramViewKind::general;
        attribute :>> presentationKind = (PresentationKind::blockDiagram);
        attribute :>> autoPopulate = true;
        part :>> selectionQuery {
            attribute :>> includeElementKinds = ("User", "UseContext", "OperationalEntity");
        }
        ref :>> viewpointDefinition = systemContextViewpoint;
    }
    view intendedUseView : MemoView {
        @MemoIdentity { :>> providedId = "SRS-VW-CTX-02"; :>> label = "Intended use"; :>> shortDescription = "What the device is for, for whom, and where."; }
        attribute :>> presentationKind = (PresentationKind::narrativeSection);
        attribute :>> autoPopulate = true;
        part :>> selectionQuery {
            attribute :>> includeElementKinds = ("IntendedUse");
        }
        ref :>> viewpointDefinition = systemContextViewpoint;
    }
    view usersView : MemoView {
        @MemoIdentity { :>> providedId = "SRS-VW-CTX-03"; :>> label = "Users"; :>> shortDescription = "The people who use it."; }
        attribute :>> presentationKind = (PresentationKind::narrativeSection);
        attribute :>> autoPopulate = true;
        part :>> selectionQuery {
            attribute :>> includeElementKinds = ("User");
        }
        ref :>> viewpointDefinition = systemContextViewpoint;
    }
    view useEnvironmentView : MemoView {
        @MemoIdentity { :>> providedId = "SRS-VW-CTX-04"; :>> label = "Use environment"; :>> shortDescription = "Where it is used and the conditions it must work in."; }
        attribute :>> presentationKind = (PresentationKind::narrativeSection);
        attribute :>> autoPopulate = true;
        part :>> selectionQuery {
            attribute :>> includeElementKinds = ("UseContext");
        }
        ref :>> viewpointDefinition = systemContextViewpoint;
    }

    viewpoint clinicalUseCasesViewpoint : MemoViewpoint {
        @MemoIdentity { :>> providedId = "SRS-VP-UC"; :>> label = "Clinical use cases"; :>> shortDescription = "What people set out to do with it, and how a procedure runs step by step."; }
        doc /* A procedure is told as a use case and a workflow: the normal course from docking to undocking, and what happens when an arm faults. */
        attribute :>> purpose = "What people set out to do with it, and how a procedure runs step by step.";
        ref :>> memoStakeholders = (clinicalEngineer, usabilityEngineer);
        ref :>> framedConcerns = (surgeonInControl, liveViewDuringMotion);
        attribute :>> group = "architectureDescription";
        attribute :>> explorerOrder = 2;
    }
    view useCaseDiagramView : MemoDiagramView {
        @MemoIdentity { :>> providedId = "SRS-VW-UC-03"; :>> label = "Use case diagram"; :>> shortDescription = "Who takes part in each use case, and the system it is performed with."; }
        doc /* The surgeon and the OR team both take part in a procedure; the surgical robotic system is its subject. */
        attribute :>> viewKind = DiagramViewKind::general;
        attribute :>> presentationKind = (PresentationKind::blockDiagram);
        attribute :>> autoPopulate = true;
        part :>> selectionQuery {
            attribute :>> includeElementKinds = ("User", "OperationalUseCase", "System");
            attribute :>> includeRelationshipKinds = ("ParticipatesIn", "HasSubject");
        }
        ref :>> viewpointDefinition = clinicalUseCasesViewpoint;
    }
    view useCasesView : MemoView {
        @MemoIdentity { :>> providedId = "SRS-VW-UC-01"; :>> label = "Use cases"; :>> shortDescription = "What people set out to do with it."; }
        attribute :>> presentationKind = (PresentationKind::narrativeSection);
        attribute :>> autoPopulate = true;
        part :>> selectionQuery {
            attribute :>> includeElementKinds = ("OperationalUseCase");
        }
        ref :>> viewpointDefinition = clinicalUseCasesViewpoint;
    }
    view workflowView : MemoDiagramView {
        @MemoIdentity { :>> providedId = "SRS-VW-UC-02"; :>> label = "Surgical procedure"; :>> shortDescription = "The procedure, scenario by scenario, step by step."; }
        attribute :>> viewKind = DiagramViewKind::actionflow;
        attribute :>> presentationKind = (PresentationKind::activityDiagram);
        attribute :>> autoPopulate = true;
        part :>> selectionQuery {
            attribute :>> includeElementKinds = ("OperationalWorkflow");
        }
        ref :>> viewpointDefinition = clinicalUseCasesViewpoint;
    }

    viewpoint requirementsViewpoint : MemoViewpoint {
        @MemoIdentity { :>> providedId = "SRS-VP-REQ"; :>> label = "Requirements"; :>> shortDescription = "Needs, and the requirements that come from them."; }
        doc /* Requirements come from the surgeon’s needs and from the hazard analysis. Each names the part that meets it. */
        attribute :>> purpose = "Needs, and the requirements that come from them.";
        ref :>> memoStakeholders = (systemArchitect, regulatoryEngineer, verificationEngineer);
        ref :>> framedConcerns = (traceability);
        attribute :>> group = "architectureDescription";
        attribute :>> explorerOrder = 3;
    }
    view needsView : MemoView {
        @MemoIdentity { :>> providedId = "SRS-VW-REQ-01"; :>> label = "Needs"; :>> shortDescription = "What users need, in their words."; }
        attribute :>> presentationKind = (PresentationKind::narrativeSection);
        attribute :>> autoPopulate = true;
        part :>> selectionQuery {
            attribute :>> includeElementKinds = ("Need");
        }
        ref :>> viewpointDefinition = requirementsViewpoint;
    }
    view systemRequirementsView : MemoView {
        @MemoIdentity { :>> providedId = "SRS-VW-REQ-02"; :>> label = "System requirements"; :>> shortDescription = "What the system shall do."; }
        attribute :>> presentationKind = (PresentationKind::narrativeSection);
        attribute :>> autoPopulate = true;
        part :>> selectionQuery {
            attribute :>> includeElementKinds = ("Requirement");
        }
        ref :>> viewpointDefinition = requirementsViewpoint;
    }
    view requirementTraceView : MemoDiagramView {
        @MemoIdentity { :>> providedId = "SRS-VW-REQ-03"; :>> label = "Requirement traceability"; :>> shortDescription = "Where each requirement comes from, and the part that meets it."; }
        doc /* Read left to right: a need or a hazard leads to a requirement, and a logical component satisfies it. A requirement with nothing on its left has no reason; one with nothing on its right is not met. */
        attribute :>> viewKind = DiagramViewKind::general;
        attribute :>> presentationKind = (PresentationKind::blockDiagram);
        attribute :>> autoPopulate = true;
        part :>> selectionQuery {
            attribute :>> includeElementKinds = ("Need", "Hazard", "Requirement", "LogicalComponent");
            attribute :>> includeRelationshipKinds = ("DerivesFrom", "SatisfiedBy");
        }
        ref :>> viewpointDefinition = requirementsViewpoint;
    }

    viewpoint functionalViewpoint : MemoViewpoint {
        @MemoIdentity { :>> providedId = "SRS-VP-FUN"; :>> label = "Functional view"; :>> shortDescription = "The functions it performs and the order they run in."; }
        doc /* Teleoperation is one function broken into steps: read the hands, scale and filter, drive the joints, check them independently, hold on a mismatch. */
        attribute :>> purpose = "The functions it performs and the order they run in.";
        ref :>> memoStakeholders = (systemArchitect, softwareArchitect);
        ref :>> framedConcerns = (surgeonInControl, noUnintendedMotion);
        attribute :>> group = "architectureDescription";
        attribute :>> explorerOrder = 4;
    }
    view functionsView : MemoView {
        @MemoIdentity { :>> providedId = "SRS-VW-FUN-01"; :>> label = "Functions"; :>> shortDescription = "What the system does, and which part does it."; }
        attribute :>> presentationKind = (PresentationKind::narrativeSection);
        attribute :>> autoPopulate = true;
        part :>> selectionQuery {
            attribute :>> includeElementKinds = ("SystemFunction");
        }
        ref :>> viewpointDefinition = functionalViewpoint;
    }
    view functionalFlowsView : MemoDiagramView {
        @MemoIdentity { :>> providedId = "SRS-VW-FUN-02"; :>> label = "Functional flows"; :>> shortDescription = "The order the functions run in."; }
        attribute :>> viewKind = DiagramViewKind::actionflow;
        attribute :>> presentationKind = (PresentationKind::activityDiagram);
        attribute :>> autoPopulate = true;
        part :>> selectionQuery {
            attribute :>> includeElementKinds = ("FunctionalFlow");
        }
        ref :>> viewpointDefinition = functionalViewpoint;
    }

    viewpoint logicalViewpoint : MemoViewpoint {
        @MemoIdentity { :>> providedId = "SRS-VP-LOG"; :>> label = "Logical architecture"; :>> shortDescription = "Its subsystems, their components, and the interfaces between them."; }
        doc /* The system is five subsystems: the console the surgeon sits at, the patient cart that holds the arms, the vision tower, the control computers, and the cabling and power that join them. */
        attribute :>> purpose = "Its subsystems, their components, and the interfaces between them.";
        ref :>> memoStakeholders = (systemArchitect, softwareArchitect, hardwareEngineer);
        ref :>> framedConcerns = (interfacesDeclared, noUnintendedMotion);
        attribute :>> group = "architectureDescription";
        attribute :>> explorerOrder = 5;
    }
    view decompositionView : MemoDiagramView {
        @MemoIdentity { :>> providedId = "SRS-VW-LOG-01"; :>> label = "Subsystems and components"; :>> shortDescription = "Each subsystem and the components it is made of."; }
        attribute :>> viewKind = DiagramViewKind::general;
        attribute :>> presentationKind = (PresentationKind::blockDiagram);
        attribute :>> autoPopulate = true;
        part :>> selectionQuery {
            attribute :>> includeElementKinds = ("System", "Subsystem", "LogicalComponent");
        }
        ref :>> viewpointDefinition = logicalViewpoint;
    }
    view interconnectionView : MemoDiagramView {
        @MemoIdentity { :>> providedId = "SRS-VW-LOG-02"; :>> label = "Interfaces"; :>> shortDescription = "What connects to what, read from sender to receiver."; }
        attribute :>> viewKind = DiagramViewKind::interconnection;
        attribute :>> presentationKind = (PresentationKind::internalDiagram);
        attribute :>> autoPopulate = true;
        part :>> selectionQuery {
            attribute :>> includeElementKinds = ("LogicalComponent");
        }
        ref :>> viewpointDefinition = logicalViewpoint;
    }

    viewpoint allocationViewpoint : MemoViewpoint {
        @MemoIdentity { :>> providedId = "SRS-VP-ALC"; :>> label = "Allocation & realization"; :>> shortDescription = "Which built thing performs each function, and what hardware and software realize each logical component."; }
        doc /* The logical architecture says what the system is made of; this chapter says how it is built. Each function is allocated to the software or hardware that performs it, and each logical component is realized by a software component or a hardware item. A component nothing realizes is a responsibility no one builds. */
        attribute :>> purpose = "Which built thing performs each function, and what hardware and software realize each logical component.";
        ref :>> memoStakeholders = (systemArchitect, softwareArchitect, hardwareEngineer);
        ref :>> framedConcerns = (designIsBuilt, traceability);
        attribute :>> group = "architectureDescription";
        attribute :>> explorerOrder = 6;
    }
    view functionAllocationView : MemoDiagramView {
        @MemoIdentity { :>> providedId = "SRS-VW-ALC-01"; :>> label = "Function allocation"; :>> shortDescription = "Each function, and the software or hardware it is allocated to."; }
        doc /* The hardware reads the surgeon's hands; motion control scales and filters the motion and drives the joints; the safety monitor checks the joint positions and holds the arms on a mismatch, so the check never runs in the software it checks. */
        attribute :>> viewKind = DiagramViewKind::general;
        attribute :>> presentationKind = (PresentationKind::blockDiagram);
        attribute :>> autoPopulate = true;
        part :>> selectionQuery {
            attribute :>> includeElementKinds = ("SystemFunction", "SoftwareSystem", "SoftwareComponent", "PhysicalAssembly");
            attribute :>> includeRelationshipKinds = ("AllocatedTo");
        }
        ref :>> viewpointDefinition = allocationViewpoint;
    }
    view realizationView : MemoDiagramView {
        @MemoIdentity { :>> providedId = "SRS-VW-ALC-02"; :>> label = "Realization"; :>> shortDescription = "Each logical component, and the hardware or software that realizes it."; }
        doc /* Read left to right, from the logical design to what is built. The two motion channels are realized by separate software components, motion control and the safety monitor; Controls & Safety is realized by the position encoders and the fail-safe brakes. */
        attribute :>> viewKind = DiagramViewKind::general;
        attribute :>> presentationKind = (PresentationKind::blockDiagram);
        attribute :>> autoPopulate = true;
        part :>> selectionQuery {
            attribute :>> includeElementKinds = ("LogicalComponent", "SoftwareComponent", "Sensor", "Actuator", "ElectronicComponent", "MechanicalPart", "OperatorInterfaceElement");
            attribute :>> includeRelationshipKinds = ("RealizedBy");
        }
        ref :>> viewpointDefinition = allocationViewpoint;
    }

    viewpoint softwareViewpoint : MemoViewpoint {
        @MemoIdentity { :>> providedId = "SRS-VP-SW"; :>> label = "Software architecture"; :>> shortDescription = "The software items and what each is responsible for."; }
        doc /* The software runs motion control, an independent safety monitor, the exchange interlock, the image pipeline and the event log. */
        attribute :>> purpose = "The software items and what each is responsible for.";
        ref :>> memoStakeholders = (softwareArchitect, safetyEngineer);
        ref :>> framedConcerns = (designIsBuilt, noUnintendedMotion);
        attribute :>> group = "architectureDescription";
        attribute :>> explorerOrder = 7;
    }
    view softwareStructureView : MemoDiagramView {
        @MemoIdentity { :>> providedId = "SRS-VW-SW-02"; :>> label = "Software structure"; :>> shortDescription = "The software system and the components it is made of."; }
        doc /* One software system of five components. Motion control and the safety monitor are separate components, as the independence of the two motion channels requires. */
        attribute :>> viewKind = DiagramViewKind::general;
        attribute :>> presentationKind = (PresentationKind::blockDiagram);
        attribute :>> autoPopulate = true;
        part :>> selectionQuery {
            attribute :>> includeElementKinds = ("SoftwareSystem", "SoftwareComponent");
            attribute :>> includeRelationshipKinds = ("Composes");
        }
        ref :>> viewpointDefinition = softwareViewpoint;
    }
    view softwareItemsView : MemoView {
        @MemoIdentity { :>> providedId = "SRS-VW-SW-01"; :>> label = "Software items"; :>> shortDescription = "The software system and its components."; }
        attribute :>> presentationKind = (PresentationKind::narrativeSection);
        attribute :>> autoPopulate = true;
        part :>> selectionQuery {
            attribute :>> includeElementKinds = ("SoftwareSystem", "SoftwareComponent", "SoftwareModule", "SOUPSoftwareModule");
        }
        ref :>> viewpointDefinition = softwareViewpoint;
    }

    viewpoint hardwareViewpoint : MemoViewpoint {
        @MemoIdentity { :>> providedId = "SRS-VP-HW"; :>> label = "Hardware architecture"; :>> shortDescription = "The assemblies, sensors, actuators and electronics that are built."; }
        doc /* The hardware is the console’s viewer and controls, the arm drives and brakes, the endoscope, the monitor, and an isolated power supply with a battery bridge. */
        attribute :>> purpose = "The assemblies, sensors, actuators and electronics that are built.";
        ref :>> memoStakeholders = (hardwareEngineer, safetyEngineer);
        ref :>> framedConcerns = (designIsBuilt, interfacesDeclared);
        attribute :>> group = "architectureDescription";
        attribute :>> explorerOrder = 8;
    }
    view hardwareStructureView : MemoDiagramView {
        @MemoIdentity { :>> providedId = "SRS-VW-HW-02"; :>> label = "Hardware structure"; :>> shortDescription = "The physical assembly, its parts, and the physical flows between them."; }
        doc /* The physical assembly and its parts. The one physical flow is the mechanical force from the joint drive actuator to the instrument shaft. */
        attribute :>> viewKind = DiagramViewKind::general;
        attribute :>> presentationKind = (PresentationKind::blockDiagram);
        attribute :>> autoPopulate = true;
        part :>> selectionQuery {
            attribute :>> includeElementKinds = ("PhysicalAssembly", "Sensor", "Actuator", "ElectronicComponent", "MechanicalPart", "OperatorInterfaceElement");
            attribute :>> includeRelationshipKinds = ("Composes", "Flow");
        }
        ref :>> viewpointDefinition = hardwareViewpoint;
    }
    view hardwareItemsView : MemoView {
        @MemoIdentity { :>> providedId = "SRS-VW-HW-01"; :>> label = "Hardware items"; :>> shortDescription = "The physical assembly and its parts."; }
        attribute :>> presentationKind = (PresentationKind::narrativeSection);
        attribute :>> autoPopulate = true;
        part :>> selectionQuery {
            attribute :>> includeElementKinds = ("PhysicalAssembly", "Sensor", "Actuator", "ElectronicComponent", "MechanicalPart", "OperatorInterfaceElement");
        }
        ref :>> viewpointDefinition = hardwareViewpoint;
    }

    viewpoint riskViewpoint : MemoViewpoint {
        @MemoIdentity { :>> providedId = "SRS-VP-RISK"; :>> label = "Risk management"; :>> shortDescription = "Hazards, what causes them, and how the design reduces them."; }
        doc /* Each hazard is traced from its cause to the harm it can do, and to the controls that reduce it and the tests that check them. */
        attribute :>> purpose = "Hazards, what causes them, and how the design reduces them.";
        ref :>> memoStakeholders = (safetyEngineer, systemArchitect);
        ref :>> framedConcerns = (noUnintendedMotion, liveViewDuringMotion);
        attribute :>> group = "architectureDescription";
        attribute :>> explorerOrder = 9;
    }
    view hazardChainView : MemoDiagramView {
        @MemoIdentity { :>> providedId = "SRS-VW-RISK-03"; :>> label = "Hazard chains"; :>> shortDescription = "From cause, to hazard, to hazardous situation, to harm, with the controls that reduce each hazard."; }
        doc /* Each chain reads left to right, from what goes wrong to who is hurt; the controls point at the hazard they reduce. */
        attribute :>> viewKind = DiagramViewKind::general;
        attribute :>> presentationKind = (PresentationKind::blockDiagram);
        attribute :>> autoPopulate = true;
        part :>> selectionQuery {
            attribute :>> includeElementKinds = ("HazardCause", "Hazard", "HazardousSituation", "Harm", "RiskControlMeasure");
            attribute :>> includeRelationshipKinds = ("TracesRisk", "Mitigates");
        }
        ref :>> viewpointDefinition = riskViewpoint;
        @MemoLayout { :>> autoLayout = true; :>> coordinateSpace = "context-child-v1"; }
        @MemoLayoutNode { :>> element = "memo_surgical_robot_clinical_safety::exchangeInterlock"; :>> parentElement = ""; :>> x = 20; :>> y = 270; :>> width = 265.5; :>> height = 52; }
        @MemoLayoutNode { :>> element = "memo_surgical_robot_clinical_safety::headPresenceInterlock"; :>> parentElement = ""; :>> x = 318; :>> y = 472; :>> width = 220.5; :>> height = 52; }
        @MemoLayoutNode { :>> element = "memo_surgical_robot_clinical_safety::independentPositionMonitor"; :>> parentElement = ""; :>> x = 20; :>> y = 472; :>> width = 258; :>> height = 52; }
        @MemoLayoutNode { :>> element = "memo_surgical_robot_clinical_safety::lossOfView"; :>> parentElement = ""; :>> x = 264; :>> y = 44; :>> width = 340.5; :>> height = 52; }
        @MemoLayoutNode { :>> element = "memo_surgical_robot_clinical_safety::motionDuringExchange"; :>> parentElement = ""; :>> x = 339; :>> y = 270; :>> width = 318; :>> height = 52; }
        @MemoLayoutNode { :>> element = "memo_surgical_robot_clinical_safety::unintendedMotion"; :>> parentElement = ""; :>> x = 63; :>> y = 694; :>> width = 258; :>> height = 52; }
        @MemoLayoutNode { :>> element = "memo_surgical_robot_clinical_safety::videoWatchdog"; :>> parentElement = ""; :>> x = 20; :>> y = 44; :>> width = 190.5; :>> height = 52; }
    }
    view hazardsView : MemoView {
        @MemoIdentity { :>> providedId = "SRS-VW-RISK-01"; :>> label = "Hazards"; :>> shortDescription = "From cause, to hazard, to harm, to the controls and their checks."; }
        attribute :>> presentationKind = (PresentationKind::riskTable);
        attribute :>> autoPopulate = true;
        part :>> selectionQuery {
            attribute :>> includeElementKinds = ("Hazard");
        }
        ref :>> viewpointDefinition = riskViewpoint;
    }
    view riskControlsView : MemoView {
        @MemoIdentity { :>> providedId = "SRS-VW-RISK-02"; :>> label = "Risk controls"; :>> shortDescription = "The design measures that reduce the hazards."; }
        attribute :>> presentationKind = (PresentationKind::narrativeSection);
        attribute :>> autoPopulate = true;
        part :>> selectionQuery {
            attribute :>> includeElementKinds = ("RiskControlMeasure");
        }
        ref :>> viewpointDefinition = riskViewpoint;
    }
    view independentMonitoringView : MemoDiagramView {
        @MemoIdentity { :>> providedId = "SRS-VW-RISK-04"; :>> label = "Independent monitoring"; :>> shortDescription = "The motion control channel, the monitor channel independent of it, and what each connects to."; }
        doc /* The safety pattern the design rests on. The monitor channel has its own encoder set and a diverse processor; it watches the motion control channel's heartbeat and the arm positions, and stops the arms through Controls & Safety on its own. The two channels share no sensing, power or processing (common-cause analysis SRS-CCA-01). */
        attribute :>> viewKind = DiagramViewKind::interconnection;
        attribute :>> presentationKind = (PresentationKind::internalDiagram);
        attribute :>> autoPopulate = true;
        part :>> selectionQuery {
            attribute :>> includeElementIds = ("SRS-LC-011", "SRS-LC-012", "SRS-LC-004", "SRS-LC-006");
            attribute :>> includeRelationshipKinds = ("IndependentOf", "Interface");
        }
        ref :>> viewpointDefinition = riskViewpoint;
    }

    viewpoint cybersecurityViewpoint : MemoViewpoint {
        @MemoIdentity { :>> providedId = "SRS-VP-CYB"; :>> label = "Cybersecurity"; :>> shortDescription = "Assets, trust boundaries, threats and the protections against them."; }
        doc /* The asset that matters most is the stream of motion commands: no command may come from the hospital network. */
        attribute :>> purpose = "Assets, trust boundaries, threats and the protections against them.";
        ref :>> memoStakeholders = (securityEngineer);
        ref :>> framedConcerns = (commandIntegrity);
        attribute :>> group = "architectureDescription";
        attribute :>> explorerOrder = 10;
    }
    view threatModelView : MemoDiagramView {
        @MemoIdentity { :>> providedId = "SRS-VW-CYB-04"; :>> label = "Threat model"; :>> shortDescription = "The asset, the trust boundary it crosses, the threat to it, and the requirement and protection that answer it."; }
        doc /* The motion command stream is the asset; the hospital network boundary is where trust ends. */
        attribute :>> viewKind = DiagramViewKind::general;
        attribute :>> presentationKind = (PresentationKind::blockDiagram);
        attribute :>> autoPopulate = true;
        part :>> selectionQuery {
            attribute :>> includeElementKinds = ("CybersecurityAsset", "TrustBoundary", "Threat", "CyberMitigation", "SecurityRequirement");
            attribute :>> includeRelationshipKinds = ("ThreatenedBy", "CrossesTrustBoundary", "DerivesCyberRequirement");
        }
        ref :>> viewpointDefinition = cybersecurityViewpoint;
    }
    view assetsView : MemoView {
        @MemoIdentity { :>> providedId = "SRS-VW-CYB-01"; :>> label = "Assets and trust boundaries"; :>> shortDescription = "What must be protected, and where trust ends."; }
        attribute :>> presentationKind = (PresentationKind::narrativeSection);
        attribute :>> autoPopulate = true;
        part :>> selectionQuery {
            attribute :>> includeElementKinds = ("CybersecurityAsset", "TrustBoundary");
        }
        ref :>> viewpointDefinition = cybersecurityViewpoint;
    }
    view threatsView : MemoView {
        @MemoIdentity { :>> providedId = "SRS-VW-CYB-02"; :>> label = "Threats and protections"; :>> shortDescription = "What could attack it and what stops it."; }
        attribute :>> presentationKind = (PresentationKind::narrativeSection);
        attribute :>> autoPopulate = true;
        part :>> selectionQuery {
            attribute :>> includeElementKinds = ("Threat", "CyberMitigation");
        }
        ref :>> viewpointDefinition = cybersecurityViewpoint;
    }
    view securityRequirementsView : MemoView {
        @MemoIdentity { :>> providedId = "SRS-VW-CYB-03"; :>> label = "Security requirements"; :>> shortDescription = "The requirements the threats lead to."; }
        attribute :>> presentationKind = (PresentationKind::narrativeSection);
        attribute :>> autoPopulate = true;
        part :>> selectionQuery {
            attribute :>> includeElementKinds = ("SecurityRequirement");
        }
        ref :>> viewpointDefinition = cybersecurityViewpoint;
    }

    viewpoint verificationViewpoint : MemoViewpoint {
        @MemoIdentity { :>> providedId = "SRS-VP-VV"; :>> label = "Verification & validation"; :>> shortDescription = "The checks, and which requirements and controls they cover."; }
        doc /* Every requirement and risk control is meant to have a test. This chapter shows which do. */
        attribute :>> purpose = "The checks, and which requirements and controls they cover.";
        ref :>> memoStakeholders = (verificationEngineer, regulatoryEngineer);
        ref :>> framedConcerns = (traceability);
        attribute :>> group = "architectureDescription";
        attribute :>> explorerOrder = 11;
    }
    view coverageView : MemoView {
        @MemoIdentity { :>> providedId = "SRS-VW-VV-01"; :>> label = "Coverage"; :>> shortDescription = "Which requirements have a check, and which do not yet."; }
        attribute :>> presentationKind = (PresentationKind::traceMatrix);
        attribute :>> autoPopulate = true;
        part :>> selectionQuery {
            attribute :>> includeElementKinds = ("Requirement", "SecurityRequirement");
        }
        ref :>> viewpointDefinition = verificationViewpoint;
    }
    view verificationCasesView : MemoView {
        @MemoIdentity { :>> providedId = "SRS-VW-VV-02"; :>> label = "Verification cases"; :>> shortDescription = "Each test, what it checks and how it passes."; }
        attribute :>> presentationKind = (PresentationKind::narrativeSection);
        attribute :>> autoPopulate = true;
        part :>> selectionQuery {
            attribute :>> includeElementKinds = ("VerificationCase");
        }
        ref :>> viewpointDefinition = verificationViewpoint;
    }
    view verificationTraceView : MemoDiagramView {
        @MemoIdentity { :>> providedId = "SRS-VW-VV-03"; :>> label = "Verification traceability"; :>> shortDescription = "Each requirement and control, and the test that checks it."; }
        doc /* Read left to right. Anything with no arrow to a test is not yet checked. */
        attribute :>> viewKind = DiagramViewKind::general;
        attribute :>> presentationKind = (PresentationKind::blockDiagram);
        attribute :>> autoPopulate = true;
        part :>> selectionQuery {
            attribute :>> includeElementKinds = ("Requirement", "SecurityRequirement", "RiskControlMeasure", "CyberMitigation", "VerificationCase");
            attribute :>> includeRelationshipKinds = ("VerifiedBy");
        }
        ref :>> viewpointDefinition = verificationViewpoint;
    }
}
