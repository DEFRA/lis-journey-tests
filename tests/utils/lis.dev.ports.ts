// lis-dev has copies of some services that are broken on purpose, each on its own port (its
// journey-tests compose profile, listed in its README). A feature or scenario says which one it runs
// against with a tag, e.g. @cattleapi-port-8092. Without a tag it uses the normal service.
// The tags are:
// - @frontoffice-port-<port>  the front office
// - @cattleapi-port-<port>    the Cattle API
// - @homebff-port-<port>      the cattle home BFF
export function lisDevAddress(
  tags: string[],
  service: 'frontoffice' | 'cattleapi' | 'homebff'
): string | undefined {
  const prefix = `@${service}-port-`
  const tag = tags.find((name) => name.startsWith(prefix))
  return tag && `http://localhost:${tag.slice(prefix.length)}`
}
