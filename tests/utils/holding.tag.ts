// A feature that needs a holding to itself names it with a tag such as @holding-22-005-0005
// (for 22/005/0005), so the hooks know which holding to clear
const holdingTagPrefix = '@holding-'

export function holdingOf(tags: string[], journeyTag: string) {
  const holdingTag = tags.find((tag) => tag.startsWith(holdingTagPrefix))
  if (!holdingTag) {
    throw new Error(
      `Every ${journeyTag} feature needs a tag naming its holding, e.g. @holding-22-005-0005`
    )
  }
  return holdingTag.slice(holdingTagPrefix.length).replaceAll('-', '/')
}
