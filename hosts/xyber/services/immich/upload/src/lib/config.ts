import { env } from "bun"
import * as z from "zod"

const Config = z.object({
  IMMICH_API_KEY: z.string(),
  IMMICH_INSTANCE_URL: z.string(),
  PATHS: z.array(z.string()),
  CAN_DELETE_LABELS: z.array(z.string()),
  MQTT_BROKER_URL: z.string().default("mqtt://localhost:1883"),
})

const importConfig = async (path: string) => {
  try {
    const config: Record<string, unknown> = await import(path, {
      with: { type: "toml" },
    })

    if (config.import && Array.isArray(config.import)) {
      for (const importPath of config.import) {
        const importedConfig = await importConfig(importPath)
        Object.assign(config, importedConfig)
      }
    }

    return config
  } catch (error) {
    console.warn(`Failed to import config from ${path}: ${error}`)
    return {}
  }
}

export const loadConfig = async () => {
  if (!env.CONFIG_FILE) {
    throw new Error("CONFIG_FILE environment variable is not set")
  }

  const config = await importConfig(env.CONFIG_FILE)
  return Config.parse(config)
}
