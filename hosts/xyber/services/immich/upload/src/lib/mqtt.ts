import mqtt from "mqtt"
import type { Device } from "$lib/device"

const TOPICS = {
  DEVICE: "immich-upload/device",
  UPLOAD: "immich-upload/upload",
  STATUS: "immich-upload/status",
} as const

export class MQTTClient implements Disposable {
  private client: mqtt.MqttClient

  constructor(config: { MQTT_BROKER_URL: string }) {
    this.client = mqtt.connect(config.MQTT_BROKER_URL)
    this.subscribe()
    this.client.on("message", this.onMessage)
  }

  subscribe() {
    this.client.subscribe(TOPICS.UPLOAD)
  }

  private device: Device | null = null

  onMessage: mqtt.OnMessageCallback = (topic, message) => {
    switch (topic) {
      case TOPICS.UPLOAD: {
        // Assume message is a button press payload
        if (!this.device) {
          this.setStatus("No device selected for upload")
          return
        }

        this.setStatus(`Starting upload for ${this.device.friendlyName}`)
        // TODO: Trigger upload process for the selected device
        return
      }
    }
  }

  setDevice(device: Device) {
    this.device = device
  }

  setStatus(status: string) {
    this.client.publish(TOPICS.STATUS, status)
  }

  [Symbol.dispose]() {
    this.client.end()
  }
}
