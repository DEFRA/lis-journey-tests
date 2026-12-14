// Temporary lis-dev change for report.a.cattle.death.limit.feature: adds UK324537120001-050 on
// 22/001/0001 to the death BFF's UnallocatedEarTag__Data. Usage:
//   node bin/add-death-limit-ear-tags.js ../lis-dev/.tools/compose/cattle-death.yml
// Writes a backup next to it (cattle-death.yml.bak) the first time; copy that back to undo.
const fs = require('fs')

const file = process.argv[2]
const backup = `${file}.bak`
const yml = fs.readFileSync(file, 'utf8')
const pattern = /(UnallocatedEarTag__Data:\s*)([A-Za-z0-9+/=]+)/
const match = yml.match(pattern)

if (!match) {
  throw new Error(`No UnallocatedEarTag__Data in ${file}`)
}

const tags = JSON.parse(Buffer.from(match[2], 'base64').toString('utf8'))
let added = 0

for (let n = 1; n <= 50; n++) {
  const tag = `UK3245371200${String(n).padStart(2, '0')}`

  if (!tags.some((entry) => entry.tag === tag)) {
    tags.push({ cph: '22/001/0001', tag })
    added++
  }
}

if (!fs.existsSync(backup)) {
  fs.copyFileSync(file, backup)
}

const encoded = Buffer.from(JSON.stringify(tags)).toString('base64')
fs.writeFileSync(file, yml.replace(pattern, `$1${encoded}`))
console.log(`Added ${added} ear tags (${tags.length} in the list). Backup: ${backup}`)
