import assert from 'node:assert/strict';
import { cpSync, mkdtempSync, realpathSync, rmSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { basename, dirname, join, resolve } from 'node:path';
import { describe, it } from 'node:test';
import { fileURLToPath } from 'node:url';
import {
    RECOMMENDED_COMPILER,
    collectApiConstraints,
    computeWorkspaceMembership,
    deriveModelViews,
    loadProjectModel,
    validateModel,
    validateViews,
} from '@memoarchitect/tools';

const REPO_ROOT = resolve(dirname(fileURLToPath(import.meta.url)), '..');
const COMPILER = process.env.MEMO_TEST_COMPILER ?? process.env.MEMO_TOOLCHAIN_COMPILER ?? RECOMMENDED_COMPILER;

function copyProjectToScratch(dir, prefix) {
    const scratch = realpathSync(mkdtempSync(join(tmpdir(), prefix)));
    cpSync(dir, scratch, {
        recursive: true,
        filter: src => !['.git', '.memo', 'node_modules', '_site', 'memo.user.yaml'].includes(basename(src)),
    });
    return scratch;
}

function checkViews(project, subject, expected) {
    const { model, registries } = project;
    assert.deepEqual(validateViews(model, registries.kindRegistry, registries.relationshipRegistry), []);
    const { diagrams } = deriveModelViews(model, registries.kindRegistry);
    const drawings = diagrams.filter(d => d.diagramType !== 'browser');
    const name = d => d.elementId.split('::').at(-1);
    assert.deepEqual(drawings.map(name).sort(), Object.keys(expected).sort());
    for (const d of drawings) {
        const [definition, counts] = expected[name(d)];
        assert.equal(d.viewDefinition, definition, d.id);
        const ids = new Set(d.elementIds);
        const edges = model.relationships.filter(r => ids.has(r.sourceId) && ids.has(r.targetId));
        const selectors = (d.relationshipTypes ?? []).map(k => k.toLowerCase()).sort();
        // Activity diagrams infer their control edges from the exposed actions.
        const kinds = d.diagramKind === 'activity' ? [] : Object.keys(counts).map(k => k.toLowerCase());
        assert.deepEqual(selectors, kinds.sort(), d.id);
        for (const [type, count] of Object.entries(counts)) {
            assert.equal(edges.filter(r => r.type === type).length, count, d.id + ' ' + type);
        }
        if (definition === 'MemoFunctionalTreeView') {
            assert.equal(d.diagramKind, 'tree');
            assert.equal(ids.size, 6);
            const root = model.relationships.find(r => r.type === 'functionalRoot' && ids.has(r.targetId));
            assert.equal(root?.sourceId, 'memo_surgical_robot::SurgicalRobotSystem');
            assert.ok([...ids].every(id => model.elements.get(id).kind === 'SystemFunction'));
            assert.ok(edges.every(edge => edge.type === 'composes' && edge.sourceId === root.targetId));
        }
        if (d.diagramKind === 'context') {
            assert.equal(d.properties.subjectElement, subject);
            const interactions = edges.filter(r => r.type === 'interactsInContext');
            assert.equal(new Set(interactions.map(r => r.sourceId)).size, ids.size - 1);
            for (const r of interactions) {
                assert.equal(r.targetId, subject);
                assert.ok(r.attributes.contextSide && r.attributes.interactionLabel);
            }
        }
    }
    return drawings;
}

describe('robot-cell-family', () => {
    it('compiles cleanly, computes workspace membership, and passes use-case scope (CR-ONT-085)', async () => {
        const scratch = copyProjectToScratch(join(REPO_ROOT, 'robot-cell-family'), 'memo-rcf-');
        try {
            const project = await loadProjectModel({
                projectRoot: scratch,
                config: { modelName: 'robot-cell-family', toolchain: { compiler: COMPILER } },
                cache: false,
            });
            assert.ok(project.model.elements.size > 0);
            assert.ok(project.model.relationships.length > 0);

            const membership = computeWorkspaceMembership(project.model, project.registries);
            assert.equal(membership.missingSystem, false);
            const kinds = project.registries.kindRegistry;
            const diagrams = checkViews(project, 'robot_cell_family_sos::RoboticCell::manipulation', {
                manipulationContext: ['MemoContextView', { interactsInContext: 3 }],
                cellStructure: ['MemoInternalBlockView', { composes: 0, interface: 2 }],
                manipulationStructure: ['MemoInternalBlockView', { composes: 6, bind: 1, interface: 1, logicalConnector: 2 }],
                navigationStructure: ['MemoInternalBlockView', { composes: 0, logicalConnector: 1 }],
                perceptionStructure: ['MemoInternalBlockView', { composes: 0, logicalConnector: 1 }],
            });
            const diagramIds = diagrams.map(d => d.id);
            // Tools 0.27.0 looks up workspace types in the element registry only.
            // Verify each reported usage against the separate view registry and
            // the actual diagrams. Unknown and ambiguous types must still fail.
            for (const { elementId, type, candidates } of membership.unresolvedTypes) {
                const element = project.model.elements.get(elementId);
                assert.deepEqual(candidates, [], elementId);
                assert.equal(kinds.hasViewDefinition(type), true, type);
                assert.equal(element?.kind, type, elementId);
                assert.ok(diagramIds.includes(element.shortName), elementId);
            }
            const roots = membership.workspaces
                .map(w => project.model.elements.get(w.root)?.shortName)
                .sort();
            assert.deepEqual(roots, ['ManipulatorSystem', 'NavigationSystem', 'PerceptionSystem', 'RoboticCell']);

            const result = validateModel(
                project.model,
                collectApiConstraints(project.api),
                project.registries.kindRegistry,
            );
            const ucViolations = result.violations.filter(v => v.ruleId === 'CR-ONT-085');
            assert.deepEqual(ucViolations, []);
        } finally {
            rmSync(scratch, { recursive: true, force: true });
        }
    });
});

describe('surgical-robotic-system', () => {
    it('compiles cleanly with the configured compiler', async () => {
        const scratch = copyProjectToScratch(join(REPO_ROOT, 'surgical-robotic-system'), 'memo-srs-');
        try {
            const project = await loadProjectModel({
                projectRoot: scratch,
                config: { modelName: 'surgical-robotic-system', toolchain: { compiler: COMPILER } },
                cache: false,
            });
            assert.ok(project.model.elements.size > 0);
            assert.ok(project.model.relationships.length > 0);
            checkViews(project, 'memo_surgical_robot::surgicalRoboticSystem', {
                systemBoundaryView: ['MemoContextView', { interactsInContext: 3 }],
                useCaseDiagramView: ['MemoUseCaseView', { participatesIn: 2, hasSubject: 1 }],
                workflowView: ['MemoOperationalFlowView', { succession: 6 }],
                requirementTraceView: ['MemoRequirementsTraceView', { derivesFrom: 7, satisfiedBy: 5 }],
                functionalTreeView: ['MemoFunctionalTreeView', { composes: 5 }],
                functionalFlowsView: ['MemoFunctionalFlowView', { succession: 4, performs: 5 }],
                decompositionView: ['MemoBlockDefinitionView', { composes: 19 }],
                interconnectionView: ['MemoInternalBlockView', { composes: 14, interface: 16 }],
                functionAllocationView: ['MemoAllocationView', { allocatedTo: 6 }],
                realizationView: ['MemoGeneralView', { realizedBy: 15 }],
                softwareStructureView: ['MemoBlockDefinitionView', { composes: 5 }],
                hardwareStructureView: ['MemoInternalBlockView', { composes: 10, flow: 1 }],
                hazardChainView: ['MemoRiskView', { tracesRisk: 10, mitigates: 4 }],
                independentMonitoringView: ['MemoInternalBlockView', { composes: 0, independentOf: 1, interface: 5 }],
                threatModelView: ['MemoThreatModelView', { threatenedBy: 1, crossesTrustBoundary: 1, derivesCyberRequirement: 1 }],
                verificationTraceView: ['MemoRequirementsTraceView', { verifiedBy: 10 }],
                systemInterconnection: ['MemoInternalBlockView', { composes: 24, interface: 16, flow: 1, independentOf: 1 }],
            });
        } finally {
            rmSync(scratch, { recursive: true, force: true });
        }
    });
});
