import { parseArgs } from "util"
import { loadConfig } from "$lib/config"
import { createDevice } from "$lib/device"
import { TemporaryMount } from "$lib/mount"
import { upload } from "$lib/immich"
import { MQTTClient } from "$lib/mqtt"

const main = async () => {
  const { values, positionals } = parseArgs({
    args: Bun.argv.slice(2),
    options: {},
    strict: true,
    allowPositionals: true,
  })

  if (positionals.length !== 1) {
    console.error("Usage: immich-upload <device>")
    process.exitCode = 1
    return
  }

  const config = await loadConfig()

  const device = await createDevice(positionals[0]!)
  const mountpoint = `/mnt/immich-upload-${device.name}`

  using mqtt = new MQTTClient(config)

  await using mount = new TemporaryMount(device.path, mountpoint)
  await mount.open()

  const canDelete = config.CAN_DELETE_LABELS.includes(device.label)
  const deleteWarning = canDelete ? " (will delete files after upload)" : ""
  mqtt.setStatus(`Uploading ${device.friendlyName}${deleteWarning}...`)

  const response = await upload(mountpoint, canDelete, config)
  // TODO: use response for detailed output

  mqtt.setStatus(`Finished uploading ${device.friendlyName}`)
}

await main()
