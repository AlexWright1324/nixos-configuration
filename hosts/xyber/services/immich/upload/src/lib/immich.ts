import { $ } from "bun"

const createFlags = (deleteFiles: boolean) => {
  const flags = [
    "--recursive",
    "--include-hidden",
    "--json-output",
    "--no-progress",
  ]
  if (deleteFiles) {
    flags.push("--delete", "--delete-duplicates")
  }
  return flags
}

export const upload = async (
  mountpoint: string,
  deleteFiles: boolean = false,
  config: {
    IMMICH_API_KEY: string
    IMMICH_INSTANCE_URL: string
    PATHS: string[]
  },
) => {
  const pathsToUpload = config.PATHS.map((p) => `${mountpoint}/${p}`)

  const flags = createFlags(deleteFiles)
  const { stdout } = await $`immich upload ${flags} ${pathsToUpload}`
    .env({
      IMMICH_API_KEY: config.IMMICH_API_KEY,
      IMMICH_INSTANCE_URL: config.IMMICH_INSTANCE_URL,
    })
    .quiet()

  const text = stdout.toString()

  const firstbrace = text.indexOf("{")
  const lastbrace = text.lastIndexOf("}")
  if (firstbrace === -1 || lastbrace === -1 || firstbrace > lastbrace) {
    // For debugging, log the full output if we can't find valid JSON
    return { newFiles: [], duplicates: [], newAssets: [] }
  }

  const jsonText = text.slice(firstbrace, lastbrace + 1)
  try {
    return JSON.parse(jsonText) as {
      newFiles?: string[]
      duplicates?: { id: string; filepath: string }[]
      newAssets?: { id: string; filepath: string }[]
    }
  } catch (error) {
    console.error("Failed to parse JSON output from immich upload")
  }

  return { newFiles: [], duplicates: [], newAssets: [] }
}
