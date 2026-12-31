// Inject a base prefix into a standalone site, by rewriting its
// root-relative URLs in HTML and CSS files.
//
// Usage: node inject_base_prefix.mjs <dir> <prefix>

import { readdirSync, readFileSync, writeFileSync } from 'node:fs'
import { join } from 'node:path'

const [ dir, prefix ] = process.argv.slice(2)

if (!dir || !/^\/[\w.-]+$/.test(prefix ?? ''))
{
	console.error('Usage: node inject_base_prefix.mjs <dir> </prefix>')
	process.exit(1)
}

// Each pattern captures what precedes a root-relative URL.
// Protocol-relative URLs ('//host/path') are left untouched.
const cssPatterns = [
	/(url\(\s*["']?)\/(?!\/)/g,
]
const htmlPatterns = [
	/(\s(?:href|src|action|poster)=["'])\/(?!\/)/g,
	/(\scontent=["']\d+;\s*url=)\/(?!\/)/g,
	...cssPatterns,
]

let count = 0
for (const file of readdirSync(dir, { recursive: true }))
{
	const patterns = (
		file.endsWith('.html') ? htmlPatterns
			: file.endsWith('.css') ? cssPatterns
				: null
	)
	if (!patterns)
	{
		continue
	}

	const path = join(dir, file)
	const content = readFileSync(path, 'utf8')
	const result = patterns.reduce(
		(text, pattern) => text.replace(pattern, (_, before) =>
		{
			++count
			return `${before}${prefix}/`
		}),
		content,
	)
	writeFileSync(path, result)
}

if (count === 0)
{
	console.error(`No URLs found to prefix in '${dir}'`)
	process.exit(1)
}

console.log(`Prefixed ${count} URLs with '${prefix}' in '${dir}'`)
