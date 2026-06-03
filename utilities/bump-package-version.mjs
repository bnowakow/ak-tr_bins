#!/usr/bin/env node
import { execFileSync } from "node:child_process";
import { readFile, writeFile } from "node:fs/promises";
import { join } from "node:path";

const bumpType = process.argv[2];

if (!["patch", "minor"].includes(bumpType)) {
	console.error("Usage: node utilities/bump-package-version.mjs <patch|minor>");
	process.exit(1);
}

const repoRoot = execFileSync("git", ["rev-parse", "--show-toplevel"], {
	encoding: "utf8",
}).trim();

function nextVersion(currentVersion) {
	const match = /^([0-9]+)\.([0-9]+)\.([0-9]+)$/.exec(currentVersion);
	if (!match) {
		throw new Error(`Current version '${currentVersion}' is not x.y.z; cannot auto-bump ${bumpType}`);
	}

	const major = Number(match[1]);
	const minor = Number(match[2]);
	const patch = Number(match[3]);

	if (bumpType === "patch") {
		return `${major}.${minor}.${patch + 1}`;
	}

	return `${major}.${minor + 1}.0`;
}

async function readJson(fileName) {
	return JSON.parse(await readFile(join(repoRoot, fileName), "utf8"));
}

async function writeJson(fileName, value) {
	await writeFile(join(repoRoot, fileName), `${JSON.stringify(value, null, 2)}\n`);
}

const packageJson = await readJson("package.json");
const version = nextVersion(packageJson.version);
packageJson.version = version;
await writeJson("package.json", packageJson);

const packageLockJson = await readJson("package-lock.json");
packageLockJson.version = version;
if (packageLockJson.packages?.[""]) {
	packageLockJson.packages[""].version = version;
}
await writeJson("package-lock.json", packageLockJson);

console.log(`✓ Version set to ${version}`);
