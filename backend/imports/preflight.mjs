import { readFile } from 'node:fs/promises';
import { validateAcademicImport } from './academic-validation.mjs';

const sourcePath = process.argv[2];
const mappingPath = process.argv[3];

if (!sourcePath) {
  console.error('Usage: node imports/preflight.mjs <source.json> [mapping.json]');
  process.exitCode = 2;
} else {
  try {
    const source = JSON.parse(await readFile(sourcePath, 'utf8'));
    const mapping = mappingPath ? JSON.parse(await readFile(mappingPath, 'utf8')) : {};
    const result = validateAcademicImport(source, mapping);
    console.log('Academic import preflight only; no database changes were made.');
    for (const [collection, count] of Object.entries(result.counts)) {
      console.log(`${collection}: ${count}`);
    }
    const summarize = (issues) => issues.reduce((summary, issue) => {
      summary[issue.code] = (summary[issue.code] ?? 0) + 1;
      return summary;
    }, {});
    console.log('Blocking checks:', JSON.stringify(summarize(result.errors)));
    console.log('Warnings:', JSON.stringify(summarize(result.warnings)));
    for (const issue of result.warnings) {
      if (issue.code === 'semester_mismatch' || issue.code === 'audit_delete_conflicts_with_registration') {
        console.log(`${issue.code}: registration ${issue.detail}`);
      }
    }
    console.log('Destination records, permissions and relationship ownership have not been checked.');
    console.log('This command does not create an import plan or write to the database.');
    if (result.errors.length) process.exitCode = 1;
  } catch (error) {
    console.error(`Preflight failed: ${error.message}`);
    process.exitCode = 2;
  }
}