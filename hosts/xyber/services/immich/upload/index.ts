import { parseArgs } from "util"
import * as lib from "./lib"

const { positionals } = parseArgs({
  args: Bun.argv.slice(2),
  strict: true,
  allowPositionals: true,
})

if (positionals.length !== 1) {
  console.log(positionals)
  console.error("Usage: upload <device>")
  process.exit(1)
}

const deviceName = positionals[0]!
const device = `/dev/${deviceName}`
const mountpoint = `/mnt/immich-upload-${deviceName}`
const { label } = await lib.blkid(device)

const processing = async () => {
  const safeToDelete = lib.isSafeToDelete(label)
  const mounted = await lib.mount(device, mountpoint, !safeToDelete)
  if (!mounted) {
    console.error(`Failed to mount ${device} at ${mountpoint}`)
    await lib.setStatus(`Error mounting ${label ?? deviceName}`)
    return
  }

  const size = await lib.blockdev(device)
  const humanSize = lib.byteHuman(size)

  await lib.setStatus(
    `Uploading ${label ?? deviceName} (${humanSize})${safeToDelete ? " (will delete after upload)" : ""}`,
  )

  const response = await lib.upload(mountpoint, safeToDelete)
  if (response === null) {
    await lib.setStatus(`Error uploading ${label ?? deviceName}`)
    return
  }

  const statusParts = []
  if (response.newFiles !== undefined) {
    statusParts.push(`${response.newFiles.length} new files`)
  }
  if (response.duplicates !== undefined) {
    statusParts.push(`${response.duplicates.length} duplicates`)
  }
  if (response.newAssets !== undefined) {
    statusParts.push(`${response.newAssets.length} new assets`)
  }
  if (statusParts.length === 0) {
    statusParts.push("No new files")
  }

  await lib.setStatus(
    `Finished uploading ${label ?? deviceName}: ${statusParts.join(", ")}`,
  )
}

await processing().finally(async () => {
  await lib.cleanup(mountpoint)
})
