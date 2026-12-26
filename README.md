# MEMO robotics examples

This repository holds complete robotics models made with
[MEMO](https://github.com/memoarchitect/memo). It also holds a prototype of a
read-only companion viewer.

The memo repository keeps the
[focused examples](https://github.com/memoarchitect/memo/tree/main/examples).
Each of them explains one MEMO concept. For robotics, these examples are:

- `surgical-robot`: redundant and monitor channels, an interlock, a
  mechanical-force flow and a haptic operator interface.
- `ros-mobile-robot`: the ROS middleware extension.

This repository holds the complete models.

> All systems in this repository are fictional. No system describes a real device.

## See it live

GitHub Pages publishes both models after each change to `main`:

| URL | What it shows |
|---|---|
| [memoarchitect.com/memo-surgical-robotics-example](https://memoarchitect.com/memo-surgical-robotics-example/) | The dashboard of both models |
| [Surgical robot in Architect](https://memoarchitect.com/memo-surgical-robotics-example/models/surgical-robotic-system/architect/) | A read-only MEMO Architect with the surgical robot model |
| [Robot cell in Architect](https://memoarchitect.com/memo-surgical-robotics-example/models/robot-cell-family/architect/) | A read-only MEMO Architect with the robot cell model |
| [Book viewer](https://memoarchitect.com/memo-surgical-robotics-example/viewer/) | The book viewer for both models |
| [Surgical robot query console](https://memoarchitect.com/memo-surgical-robotics-example/models/surgical-robotic-system/repl/) | A SysML query console for the surgical robot model. It runs in the browser |
| [Robot cell query console](https://memoarchitect.com/memo-surgical-robotics-example/models/robot-cell-family/repl/) | A SysML query console for the robot cell model. It runs in the browser |

The site uses the latest MEMO Architect release on npm.

## MEMO on the web

| URL | What it shows |
|---|---|
| [memoarchitect.com](https://memoarchitect.com/) | The MEMO website: the products, the install commands and the release notes |
| [memoarchitect.com/memo](https://memoarchitect.com/memo/) | The ontology and tools documentation |
| [memoarchitect.com/memo-architect](https://memoarchitect.com/memo-architect/) | The MEMO Architect documentation |
| [memoarchitect.com/memo-gpca-example](https://memoarchitect.com/memo-gpca-example/) | The live GPCA infusion pump model in a read-only Architect |
| [memoarchitect.com/memo-surgical-robotics-example](https://memoarchitect.com/memo-surgical-robotics-example/) | The live surgical robot and robot cell models in a read-only Architect |

## Models

| Folder | What it is |
|---|---|
| [`surgical-robotic-system/`](surgical-robotic-system) | A surgical robot: a console, a patient cart with arms and instruments, a vision tower, control software and integration. The model has the logical architecture and the hardware and software that realize it. It applies the safety patterns of the memo `surgical-robot` example. It also has the intended use, the operating-room context, the clinical workflow and a teleoperation function chain. Three hazard chains with their controls, a small threat model, requirements, verification cases and the book views complete it |
| [`robot-cell-family/`](robot-cell-family) | A product family. A robot cell is a system of systems: navigation, manipulation and perception. The model has the interface control documents, a functional chain, clinical use cases and the robotic arm down to realization. Its `robot-platform` dependency is in `memo_packages/` |
| [`viewer/`](viewer) | A read-only viewer for any MEMO model. Open `viewer/index.html` in a browser. All content comes from the exported models |
| [`companion/`](companion) | A simple read-only viewer prototype for the surgical model. Open `companion/index.html` in a browser. The model supplies the structure. The risks, checks and workflow are sample data |

## Read in Architect

Open one model folder at a time in MEMO Architect 0.30.3 or later.

- In **surgical-robotic-system**, open **Explore → Behavior**. Choose
  **Functional tree** to see the five functions under **Teleoperate the
  instruments**. Switch to **Functional flows** to follow their execution
  order. Both diagrams are in the functional chapter of the architecture book.
- In **surgical-robotic-system**, choose **Books → Surgical Robot
  Architecture**. This book shows the context, use cases, allocation and
  implementation. Then choose **All books → Surgical Robot Assurance** for
  requirements, risks, cybersecurity and verification.
- In **robot-cell-family**, choose **Books → Robot Cell → Robot Cell
  Architecture** to see the three constituent systems. Go back to **All
  systems**. Then select the manipulator, navigation or perception system to
  read its own book. Each shelf links to its own structural view.

The book files in the `dashboards/` folder of each project select the views
for each book. The viewer includes the saved books and a table of contents organized by viewpoint.

## Check a model

1. Install the `memo` command from
   [`@memoarchitect/tools`](https://www.npmjs.com/package/@memoarchitect/tools).
2. Run these commands:

   ```bash
   cd surgical-robotic-system
   memo validate .
   ```

3. To open a model in
   [MEMO Architect](https://github.com/memoarchitect/memo-architect), run
   `memo-architect dev` in the model folder.

## Run the repository tests

The repository pins MEMO Tools 0.30.2 and MEMO Architect 0.30.3.

1. In the repository root, run `npm install`.
2. Run `npm test`.

The tests use the compiler in `MEMO_TEST_COMPILER`. If that variable is
empty, they use `MEMO_TOOLCHAIN_COMPILER`, then the recommended compiler. To
get the same result as CI:

1. Extract the SysML Toolkit 0.13.1 WASM package.
2. Set `MEMO_SYSML_TOOLKIT_WASM` to the extracted package.
3. Run this command:

   ```bash
   MEMO_TEST_COMPILER=sysml-toolkit MEMO_TOOLCHAIN_COMPILER=sysml-toolkit npm test
   ```

## Model viewer

`viewer/index.html` is the Medical Device Companion: a read-only viewer for
any MEMO model. It knows nothing about robots: it shows exported models in
plain words. The viewer is part of MEMO Architect: `memo-architect view`
opens any project in it, and `viewer/` here is that viewer written out, with
this repository's models, by `memo-architect view --output viewer`.

- **System overview**: the device's picture with callouts on its main parts
  (or a generated diagram of the system and its subsystems), an at-a-glance
  panel (purpose, users, key parts, intended use, classification), a
  System → Subsystems → Components stepper and the book's chapters.
- **The book**, laid out like an MkDocs site: a nested menu where each
  viewpoint is a chapter that folds open to its pages.
  **The model defines the book.** Every `MemoViewpoint` the project gives an
  `explorerOrder` is a chapter, in that order: its label is the title, its
  `purpose` the subtitle and its `doc` the introduction. Under the subtitle
  the chapter says who it is written for and the concerns it answers: the
  viewpoint's `memoStakeholders` and `framedConcerns`, as ISO/IEC/IEEE 42010
  frames a viewpoint, each concern with its own text. Every view that
  conforms to it (`viewpointDefinition`) is a section, in the order written,
  covering what its `selectionQuery` selects. Each drawing declares a concrete
  MEMO view definition. A `MemoContextView` names its system of interest
  through `subjectElement`. Each participant has an `InteractsInContext`
  relationship directed toward that subject, with its side and interaction
  label. `MemoBlockDefinitionView` shows decomposition, while
  `MemoInternalBlockView` shows connections within a structure. Operational
  scenarios and functional flows each expose their own ordered steps.
  Allocation and traceability matrices show the selected relationships.
  MEMO checks the diagram definition, relationship selection and selected
  content with VW-004 through VW-006.
  See [`surgical-robotic-system/model/catalog/book.sysml`](surgical-robotic-system/model/catalog/book.sysml):
  the system's own concerns (the surgeon stays in control, no unintended
  motion, never move without a live view, motion commands only from the
  console, declared interfaces, the design is built as described, every
  requirement traced, intended use stated), and viewpoints, each written for
  the engineers who hold those concerns, that frame them. Most chapters open
  or close on a diagram: use cases, requirement traceability, function
  allocation and realization, software and hardware structure, hazard
  chains, independent monitoring, the threat model and verification
  traceability. The appendix lists any element no view selects.
  A model that orders no viewpoints of its own gets the built-in book,
  ordered like a system architecture description — 1 System context (boundary diagram,
  intended use, users, use environment, external entities), 2 Clinical use
  cases (use cases, workflows step by step, use errors), 3 Requirements,
  4 Functional view, 5 Logical architecture (subsystems, interfaces,
  independence), 6 Software architecture (software items, SOUP, deployment),
  7 Hardware architecture (assemblies, physical interfaces, computing
  hardware), 8 Risk management, 9 Cybersecurity, 10 Verification &
  validation, 11 Regulatory & records. Software and hardware are told apart
  by element kind, and each element is written out in the first chapter
  that claims it, so every element of the model has one place in the book.
  Each page is written out from the model: prose built from each element's
  text, parts and relationships ("It is met by …. It is checked by ….
  It comes from …."), hazard chains told from cause to harm with their
  controls and checks, workflows as numbered steps, tables for interfaces
  and coverage, and notes where a check or control is missing. Every page
  has an "On this page" list and Previous/Next links. A chapter or page
  appears only when the model has content for it, and whatever a chapter
  does not feature is still written out in it, grouped by kind.
- **Diagrams**: every view that MEMO Architect draws on a canvas (general,
  interconnection, action flow, state transition, sequence; not browser, grid
  or geometry views) is drawn on its page as a figure, with the view's
  description as the caption and its `doc` underneath. When the view saves a
  layout (`@MemoLayout*` in its body), the figure is drawn from that layout,
  read with memo-tools' `loadViewLayouts`: its boxes, nesting, ports,
  sequence lifelines and saved connector routes; a connector the layout does
  not route is drawn box to box. When it saves none, the export arranges the
  boxes in layers along the connectors and the caption says the arrangement
  is the viewer's, not the model's. A view whose `includeRelationshipKinds`
  names connectors other than `Composes` is a trace: it is drawn flat, without
  nesting, and only what those connectors touch is drawn; the caption names
  the selected elements that have no such connector, the untraced remainder
  (a performed step that subsets a drawn function is that function, not a
  gap). A drawing's page lists the elements another page already writes
  out, and writes out only the rest. Boxes open the element they show.
  **Maximize** (or a click on the drawing) opens it over the whole window,
  like the model's canvas: drag to pan, scroll or +/− to zoom, Fit and 1:1,
  Esc to close. In the model-defined book a figure
  sits on its view's own page; in the built-in book it goes to the chapter its
  viewpoint names, on the page that describes most of what it shows. A
  context view always uses its declared boundary and interactions.
- **Elements**: each element's page links to the place in the book that describes it.
- **Ask** and search (press `/`): keyword matching over the model, no AI.

To give a model a picture, put `picture.svg` (or .png, .jpg, .webp) in its
folder, and `picture.json` to place callouts on it. See
`surgical-robotic-system/picture.json`.

Both models in this repository are already exported. To export again, or to
add another model (this needs MEMO Architect 0.27.0 or later):

```bash
npm run viewer:export
```

```bash
npx memo-architect view --output viewer path/to/another-model
```

The second command adds the model to the viewer's model list. To read one
project without writing anything here, run `npx memo-architect view` in it. The page can
also open an exported file with the folder button, without changing
`viewer/models/`. The export format is `memo-viewer/1`: elements, their
relationships, viewpoints and views, with ports folded into their owners.
A canvas view also carries `diagram`: absolute boxes,
ports and routed connectors, and `authored`, which says whether the layout
came from the model.

## Companion viewer

`companion/index.html` presents the surgical model to people who need to
understand it, not edit it:

- one level at a time (System → Subsystems → Components), with breadcrumbs;
- the same plain-language layout on every element page: what it does, what it
  is made of, its risks, how we know it works, what it connects to;
- viewpoints that each answer one question: clinical workflow, functions,
  architecture, safety and risk, verification;
- search and a keyword-based Ask (no AI).

Its structure comes from the model: `companion/model-data.js` holds the
system, subsystems and components with their responsibilities and IDs, the
interfaces between them and what realizes each one. Regenerate it after
changing the model:

```bash
npm install
npm run companion:data
```

The page keeps its own plain-language wording for each element and falls
back to the model's responsibility where it has none. Without
`model-data.js` it shows its built-in sample. Its risks, controls, checks and
workflow are sample data until the surgical model has those layers.

## Next steps

- Record the verification results of the surgical model tests as evidence.
- Remove `companion/`. The `viewer/` now shows all of its content, from the model.
- Add the robot-arm models when they are available.

## Licence

MIT. See `LICENSE`.
