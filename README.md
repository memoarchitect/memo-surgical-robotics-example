# MEMO robotics examples

This repository holds two complete robotics models made with
[MEMO](https://github.com/memoarchitect/memo). Use them as an example of how to
set up and organize a MEMO project.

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
| [`robot-cell-family/`](robot-cell-family) | A product family. A robot cell is a system of systems: navigation, manipulation and perception. The model has the interface control documents, a functional chain, clinical use cases and the robotic arm down to realization |
| [`packages/robot-platform/`](packages/robot-platform) | A local package with the parts that every product of the robot cell family shares. `robot-cell-family/memo.package.yaml` names it as a dependency |

Both models use the folder layout of a new MEMO project:

```text
model/
  methodology/project.sysml   the model's identity and method (the entrypoint)
  sos/                        what spans several systems: clinical/, arch/, assurance/
  systems/<system>/
    arch/                     operational/, functional/, logical/, hardware/, software/
    assurance/                requirements/, risk/, cybersecurity/, verification/
    viewpoints/               the diagrams and the book
```

A folder is there only when the model has content for it. Each file is one
SysML package, and it imports each package that it uses.

The `package.json` of each model lists the MEMO packages that the model uses:
the ontology and the default methodology. `import memo::*` brings in the
ontology only, so `model/methodology/project.sysml` also imports the
methodology.

## Read in Architect

Open one model folder at a time in MEMO Architect.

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
for each book. The book viewer shows the same books.

## Check a model

1. Install [Node.js](https://nodejs.org/) 26 or later. With an older version,
   npm installs an outdated MEMO Architect without a warning.
2. Install the `memo` command from
   [`@memoarchitect/tools`](https://www.npmjs.com/package/@memoarchitect/tools).
3. Select a SysML compiler, as described in the
   [compiler guide](https://memoarchitect.com/memo/how-to/install/compilers/).
4. Run these commands. The first one installs the MEMO packages that the models
   use:

   ```bash
   npm install
   cd surgical-robotic-system
   memo validate .
   ```

5. To edit a model in
   [MEMO Architect](https://github.com/memoarchitect/memo-architect), run
   `memo dev` in the model folder. To read it as a book, run `memo view` there.

To give a model a picture in the book viewer, put `picture.svg` (or .png, .jpg,
.webp) in its folder, and `picture.json` to place callouts on it. See
[`surgical-robotic-system/picture.json`](surgical-robotic-system/picture.json).

## Run the repository tests

The tests use the MEMO Tools version in the `package.json` of the repository.

1. In the repository root, run `npm install`.
2. Run `npm test`.

The tests use the compiler in `MEMO_TEST_COMPILER`. If that variable is
empty, they use `MEMO_TOOLCHAIN_COMPILER`, then the recommended compiler. To
get the same result as CI:

1. Extract the SysML Toolkit 0.14.0 WASM package.
2. Set `MEMO_SYSML_TOOLKIT_WASM` to the extracted package.
3. Run this command:

   ```bash
   MEMO_TEST_COMPILER=sysml-toolkit MEMO_TOOLCHAIN_COMPILER=sysml-toolkit npm test
   ```

## Build the site and the package

- `scripts/build-site.sh` builds the GitHub Pages site into `_site/`.
- `node scripts/build-kpar.mjs` builds the surgical robot as a
  [Sysand](https://sysand.com) package in `output/kpar/` and checks it. It does
  not publish it.

Both folders hold generated files, so they are not in Git.

## Next steps

- Record the verification results of the surgical model tests as evidence.
- Add the robot-arm models when they are available.

## Licence

MIT. See `LICENSE`.
