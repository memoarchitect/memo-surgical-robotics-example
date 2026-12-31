#!/usr/bin/env node
// Builds this repository's SysML models as Sysand archives (.kpar) in output/kpar, and checks each one the way
// sysand.com does: a fresh workspace that holds the archive and only the packages that it lists as usages itself.
// Names from a package that one of those brings in don't resolve there, so `usage` lists every package the model uses.
// It never publishes. `sysand publish` is a separate step, because a published version cannot be changed or removed.
//
// Usage:     node scripts/build-kpar.mjs
// Requires:  sysand and memo on PATH, or MEMO_SYSAND_BIN and MEMO_CLI
// Optional:  SYSAND_DEFAULT_INDEX, an index to resolve from in place of https://sysand.com
//            MEMO_VALIDATOR, the validator to check with (default: syside, which sysand.com uses)
import { spawnSync } from 'node:child_process';
import { cpSync, mkdirSync, mkdtempSync, readFileSync, readdirSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { basename, dirname, join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const REPO = resolve(dirname(fileURLToPath(import.meta.url)), '..');
const OUTPUT = join(REPO, 'output', 'kpar');
const MEMO = '^2.0.0';
const usage = (name, versionConstraint) => ({ resource: `pkg:sysand/memoarchitect/${name}`, versionConstraint });

// In dependency order. The version is the one in the model's memo.package.yaml.
const projects = [
    {
        dir: 'surgical-robotic-system',
        sources: ['model'],
        name: 'memo-surgical-robotics-example',
        description: 'Reference model of a fictional surgical robot, made with the MEMO ontology.',
        website: 'https://memoarchitect.com/memo-surgical-robotics-example/',
        usage: [
            'ontology', 'methodology-default', 'core', 'diagrams',
            'operational', 'functional', 'logical', 'implementation', 'realization',
            'requirements', 'risk', 'cybersecurity', 'verification',
        ].map(name => usage(`memo-${name}`, MEMO)),
    },
];

const sysand = process.env.MEMO_SYSAND_BIN || 'sysand';
const memo = (process.env.MEMO_CLI || 'memo').split(/\s+/);
const validator = process.env.MEMO_VALIDATOR || 'syside';

function run(command, args, cwd) {
    const result = spawnSync(command, args, { cwd, encoding: 'utf8', maxBuffer: 64 * 1024 * 1024 });
    const output = `${result.stdout ?? ''}${result.stderr ?? ''}${result.error ? `${result.error.message}\n` : ''}`;
    if (result.status !== 0) throw new Error(`${command} ${args.slice(0, 3).join(' ')} failed:\n${output}`);
    return output;
}
// SysIDE also reports names that don't resolve inside the libraries, which is for the packages to fix. Those findings are
// only counted. Any other finding fails, and so does a failed run whose findings aren't all accounted for.
function checkModel(project, sources, libraries) {
    const args = ['toolchain', 'check', '--project', project, `--toolchain.validator=${validator}`, ...sources, '--library', libraries];
    try {
        run(memo[0], [...memo.slice(1), ...args], project);
        return 0;
    } catch (error) {
        const total = Number(/, (\d+) diagnostic\(s\) not excepted, 0 stale/.exec(error.message)?.[1] ?? 0);
        const findings = error.message.split('\n').filter(line => /^.+?:\d+:\d+: (error|warning)\b/.test(line));
        const inLibraries = findings.filter(line => line.split(/:\d+:\d+: /)[0].split(/[\\/]/).includes(basename(libraries)));
        if (total > 0 && findings.length === total && inLibraries.length === total) return total;
        throw error;
    }
}
const sysmlFiles = (root, dir) => readdirSync(join(root, dir), { recursive: true })
    .map(file => join(dir, file).split('\\').join('/')).filter(file => file.endsWith('.sysml')).sort();

rmSync(OUTPUT, { recursive: true, force: true });
mkdirSync(OUTPUT, { recursive: true });
let failed = false;
for (const { dir, sources, ...info } of projects) {
    const root = join(REPO, dir);
    const version = /^version:\s*(\S+)/m.exec(readFileSync(join(root, 'memo.package.yaml'), 'utf8'))?.[1];
    if (!version) throw new Error(`${dir}/memo.package.yaml has no version`);
    const files = sources.flatMap(source => sysmlFiles(root, source));
    const staging = mkdtempSync(join(tmpdir(), 'memo-example-kpar-'));
    // Outside the workspace, so that findings in the packages can be told apart from findings in the model.
    const libraries = mkdtempSync(join(tmpdir(), 'memo-example-libraries-'));
    try {
        for (const file of files) cpSync(join(root, file), join(staging, file));
        mkdirSync(join(staging, 'LICENSES'));
        cpSync(join(REPO, 'LICENSE'), join(staging, 'LICENSES', 'MIT.txt'));
        cpSync(join(REPO, 'README.md'), join(staging, 'README.md'));
        writeFileSync(join(staging, '.project.json'), `${JSON.stringify({ publisher: 'memoarchitect', version, license: 'MIT', ...info }, null, 2)}\n`);
        writeFileSync(join(staging, '.meta.json'), `${JSON.stringify({ index: {}, created: new Date().toISOString() }, null, 2)}\n`);
        run(sysand, ['include', '--compute-checksum', ...files], staging);
        run(sysand, ['info', 'metamodel', '--set', 'sysml'], staging);
        const archive = `${info.name}-${version}.kpar`;
        run(sysand, ['build', join(OUTPUT, archive)], staging);

        // Only the listed usages, not what they bring in: a name from any other package has to fail here.
        run(sysand, ['sync'], staging);
        const installed = run(sysand, ['sources', '--only-deps'], staging).split('\n').map(line => line.trim()).filter(line => line.endsWith('.sysml'))
            .filter(file => info.usage.some(({ resource }) => file.split('\\').join('/').includes(`/memoarchitect-${resource.split('/').pop()}_`)));
        installed.forEach((file, i) => cpSync(file, join(libraries, `${i}.sysml`)));
        // One copy of each library: SysIDE reads the whole workspace, and two copies of a type don't conform to each other.
        rmSync(join(staging, '.sysand'), { recursive: true, force: true });
        const inLibraries = checkModel(staging, sources, libraries);
        if (inLibraries > 0) console.log(`  ${inLibraries} finding(s) inside the MEMO packages themselves; they don't fail this check.`);
        console.log(`✔ ${archive}: ${files.length} files, every name resolves with ${info.usage.map(u => u.resource.split('/').pop()).join(', ')}`);
    } catch (error) {
        failed = true;
        console.error(`✖ ${info.name}: ${error.message}`);
    } finally {
        rmSync(staging, { recursive: true, force: true });
        rmSync(libraries, { recursive: true, force: true });
    }
}
process.exit(failed ? 1 : 0);
