// A feature that needs a holding to itself names it with a tag such as @holding-22-005-0005
// (for 22/005/0005), so the hooks know which holding to clear
const holdingTagPrefix = '@holding-'

// Scenarios on one holding share its draft for the journey, so they need the same lock tag, which
// stops them running at the same time, e.g. @lock:birth-22-005-0005
const lockTagPrefixes: Record<string, string> = {
  '@cattlebirth': '@lock:birth-',
  '@cattledeath': '@lock:death-'
}

export function holdingOf(tags: string[], journeyTag: string) {
  const holdingTag = tags.find((tag) => tag.startsWith(holdingTagPrefix))
  if (!holdingTag) {
    throw new Error(
      `Every ${journeyTag} feature needs a tag naming its holding, e.g. @holding-22-005-0005`
    )
  }
  const holding = holdingTag.slice(holdingTagPrefix.length)

  const lockTagPrefix = lockTagPrefixes[journeyTag]
  if (lockTagPrefix && !tags.includes(lockTagPrefix + holding)) {
    throw new Error(
      `This ${journeyTag} feature needs the tag ${lockTagPrefix}${holding}`
    )
  }
  return holding.replaceAll('-', '/')
}
