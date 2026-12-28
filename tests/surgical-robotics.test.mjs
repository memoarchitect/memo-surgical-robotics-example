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
} from '@memoarchitect/tools';

const REPO_ROOT = resolve(dirname(fileURLToPath(import.meta.url)), '..');
const COMPILER = process.env.MEMO_TEST_COMPILER ?? process.env.MEMO_TOOLCHAIN_COMPILER ?? RECOMMENDED_COMPILER;

function copyProjectToScratch(dir, prefix) {
    const scratch = realpathSync(mkdtempSync(join(tmpdir(), prefix)));
    // With the local packages the repository keeps beside its models.
    for (const source of [dir, join(REPO_ROOT, 'packages')]) {
        cpSync(source, source === dir ? scratch : join(scratch, 'packages'), {
            recursive: true,
            filter: src => !['.git', '.memo', 'node_modules', '_site', 'memo.user.yaml'].includes(basename(src)),
        });
    }
    return scratch;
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
            const { diagrams } = deriveModelViews(project.model, kinds);
            const diagramIds = diagrams.map(d => d.id).sort();
            assert.deepEqual(diagramIds, [
                'cellStructure', 'manipulationStructure', 'navigationStructure', 'perceptionStructure',
            ]);
            // Membership looks up workspace types in the element registry only.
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
        } finally {
            rmSync(scratch, { recursive: true, force: true });
        }
    });
});
