// Builds data/words.tsv, the list search suggestions come from, out of a JMdict_e.gz download:
//   node scripts/words.mjs path/to/JMdict_e.gz
// Get the source file from https://www.edrdg.org/pub/Nihongo/JMdict_e.gz
// Each line is: sort key, word, reading, rank (0 is most common). Lines are sorted by key as bytes.
import { readFileSync, writeFileSync } from 'node:fs'
import { gunzipSync } from 'node:zlib'

const xml = gunzipSync(readFileSync(process.argv[2])).toString('utf8')
const all = (s, tag) => [...s.matchAll(new RegExp(`<${tag}>([\\s\\S]*?)</${tag}>`, 'g'))].map((m) => m[1])
const hira = (s) => s.replace(/[\u30a1-\u30f6]/g, (c) => String.fromCharCode(c.charCodeAt(0) - 0x60))

// nf01 to nf48 are blocks of 500 words by newspaper frequency, the rest are hand-picked common lists.
function rank(el, tag) {
  const marks = all(el, tag)
  const nf = marks.map((m) => /^nf(\d+)$/.exec(m)).filter(Boolean).map((m) => +m[1])
  let r = nf.length ? nf[0] : 99
  if (marks.includes('ichi1')) r = Math.min(r, 20)
  if (marks.some((m) => ['news1', 'spec1', 'gai1'].includes(m))) r = Math.min(r, 30)
  if (marks.length) r = Math.min(r, 60)
  return r
}

const lines = new Map()
function add(word, reading, r) {
  // Long set phrases bloat the file and nobody waits for a suggestion that far in.
  if (reading.length > 9 && r > 60) return
  for (const key of new Set([word, hira(reading)])) {
    const id = `${key}\t${word}\t${reading}`
    if (!(lines.get(id) <= r)) lines.set(id, r)
  }
}

for (const entry of all(xml, 'entry')) {
  const usable = (el, tag) => !/&s[kK];/.test(all(el, tag).join())
  const kanji = all(entry, 'k_ele').filter((k) => usable(k, 'ke_inf'))
  const kana = all(entry, 'r_ele').filter((r) => usable(r, 're_inf'))
  const oftenKana = entry.includes('<misc>&uk;</misc>')
  for (const r of kana) {
    const reading = all(r, 'reb')[0]
    const only = all(r, 're_restr')
    if (!kanji.length || oftenKana || r.includes('<re_nokanji')) add(reading, reading, rank(r, 're_pri'))
    if (r.includes('<re_nokanji')) continue
    for (const k of kanji) {
      const word = all(k, 'keb')[0]
      if (only.length && !only.includes(word)) continue
      add(word, reading, Math.max(rank(k, 'ke_pri'), rank(r, 're_pri')))
    }
  }
}
const sorted = [...lines].map(([id, r]) => Buffer.from(`${id}\t${r}\n`)).sort(Buffer.compare)
writeFileSync('data/words.tsv', Buffer.concat(sorted))
console.log(`${sorted.length} lines`)
