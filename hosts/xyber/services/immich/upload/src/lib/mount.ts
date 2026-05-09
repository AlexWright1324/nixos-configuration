import { $ } from "bun"

export type MountOptions = {
  readonly?: boolean
}

export class Mount implements AsyncDisposable {
  protected device: string
  protected options: MountOptions
  protected mountpoint: string
  protected mounted: boolean = false

  constructor(device: string, mountpoint: string, options: MountOptions = {}) {
    this.mountpoint = mountpoint
    this.device = device
    this.options = options
  }

  #createMountOptions() {
    const opts = []
    if (this.options.readonly) opts.push("ro")
    if (opts.length > 0) opts.unshift("-o")
    return opts
  }

  async open() {
    if (this.mounted) throw new Error("Already mounted")
    const mountOptions = this.#createMountOptions()
    await $`mount ${this.device} ${this.mountpoint} ${mountOptions}`.quiet()
    this.mounted = true
  }

  async close() {
    if (this.mounted) {
      await $`umount ${this.mountpoint}`.quiet()
      this.mounted = false
    }
  }

  async [Symbol.asyncDispose]() {
    return this.close()
  }
}

export class TemporaryMount extends Mount {
  protected dirCreated: boolean = false

  override async open() {
    await $`mkdir -p ${this.mountpoint}`.quiet()
    this.dirCreated = true
    await super.open()
  }

  override async close() {
    await super.close()
    if (this.dirCreated) {
      await $`rmdir ${this.mountpoint}`.quiet()
      this.dirCreated = false
    }
  }
}
