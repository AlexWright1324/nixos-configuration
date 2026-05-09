import { $ } from "bun"

const deviceNameToPath = (deviceName: string) => `/dev/${deviceName}`

export const createDevice = async (deviceName: string) => {
  const devicePath = deviceNameToPath(deviceName)
  const blockDevice = await lsblk(devicePath)
  const label = blockDevice.label ?? deviceName
  const size = blockDevice.size ?? "unknown size"

  return {
    name: deviceName,
    path: devicePath,
    label,
    size,
    friendlyName: `${label} (${size})`,
  }
}

export type Device = Awaited<ReturnType<typeof createDevice>>

export const lsblk = async (devicePath: string) => {
  const flags = ["-o", "NAME,SIZE,LABEL", "-J"]
  const json: {
    blockdevices: { name: string; size: string; label?: string }[]
  } = await $`lsblk ${flags} ${devicePath}`
    .nothrow()
    .json()
    .catch(() => ({ blockdevices: [] }))

  const blockDevice = {
    size: json.blockdevices[0]?.size,
    label: json.blockdevices[0]?.label,
  }

  return blockDevice
}
