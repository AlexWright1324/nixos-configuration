import { $ } from "bun"

const CONFIG_FILE = "/run/agenix/immich-upload"
const {
  IMMICH_API_KEY,
  IMMICH_INSTANCE_URL,
  PATHS,
  SAFE_DELETE_LABELS,
}: {
  IMMICH_API_KEY: string
  IMMICH_INSTANCE_URL: string
  PATHS: string[]
  SAFE_DELETE_LABELS: string[]
} = await import(CONFIG_FILE, {
  with: { type: "toml" },
})

export const isSafeToDelete = (label?: string): boolean => {
  if (!label) return false
  return SAFE_DELETE_LABELS.some((safeLabel) => label.includes(safeLabel))
}

export const upload = async (
  mountpoint: string,
  deleteFiles: boolean = false,
) => {
  const pathsToUpload = PATHS.map((p) => `${mountpoint}/${p}`)

  const { stdout, exitCode } = await $`
    immich upload --recursive --include-hidden --json-output --no-progress ${deleteFiles ? ["--delete", "--delete-duplicates"] : []} ${pathsToUpload}
  `
    .env({
      IMMICH_API_KEY,
      IMMICH_INSTANCE_URL,
    })
    .nothrow()

  if (exitCode !== 0) {
    console.error(`Upload command failed with exit code: ${exitCode}`)
    return null
  }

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

export const setStatus = async (status: string) => {
  await $`mosquitto_pub -h localhost -t immich-upload/status -m ${status}`
    .nothrow()
    .quiet()
}

export const blkid = async (device: string) => {
  const json: { label?: string } = await $`blkid -o json ${device}`
    .quiet()
    .nothrow()
    .json()
    .catch(() => ({}))

  return json
}

export const blockdev = async (device: string) => {
  const text = await $`blockdev --getsize64 ${device}`.nothrow().text()
  return parseInt(text)
}

export const byteHuman = (bytes: number) => {
  if (!Number.isInteger(bytes)) return ""

  const units = ["bytes", "KB", "MB", "GB", "TB"]
  let size = bytes
  let unitIndex = 0
  while (size >= 1024 && unitIndex < units.length - 1) {
    size /= 1024
    unitIndex++
  }
  return `${size.toFixed(2)} ${units[unitIndex]}`
}

export const mount = async (
  device: string,
  mountpoint: string,
  readonly: boolean = true,
) => {
  await $`mkdir -p ${mountpoint}`.nothrow().quiet()

  const { exitCode } =
    await $`mount ${readonly ? "-o ro" : []} ${device} ${mountpoint}`
      .nothrow()
      .quiet()

  if (exitCode !== 0) {
    return false
  }
  return true
}

export const cleanup = async (mountpoint: string) => {
  await $`umount ${mountpoint}`.nothrow().quiet()
  await $`rmdir ${mountpoint}`.nothrow().quiet()
}
