import { hilog } from "@kit.PerformanceAnalysisKit"

export class Logger {
  private readonly _options: Logger.Options = {
    tag: 'YesPlayNext',
    domain: 0x0000
  }

  constructor(options?: Partial<Logger.Options>) {
    if (options?.domain !== undefined) this._options.domain = options.domain
    if (options?.tag !== undefined) this._options.tag = options.tag
  }

  private stringify<T>(message: object | null) {
    try {
      return JSON.stringify(message)
    } catch (e) {
      return `[Logger] Cannot JSON.stringify message: ${e}`
    }
  }

  private serialize<T>(message: T): string {
    switch (typeof message) {
      case 'string':
        return message
      case 'object':
        return this.stringify<T>(message)
      default:
        return String(message)
    }
  }

  info<T>(message: T, ...args: ESObject[]) {
    hilog.info(this._options.domain, this._options.tag, this.serialize<T>(message), ...args)
  }

  error<T>(message: T, ...args: ESObject[]) {
    hilog.error(this._options.domain, this._options.tag, this.serialize<T>(message), ...args)
  }

  warn<T>(message: T, ...args: ESObject[]) {
    hilog.warn(this._options.domain, this._options.tag, this.serialize<T>(message), ...args)
  }

  fatal<T>(message: T, ...args: ESObject[]) {
    hilog.fatal(this._options.domain, this._options.tag, this.serialize<T>(message), ...args)
  }

  debug<T>(message: T, ...args: ESObject[]) {
    hilog.debug(this._options.domain, this._options.tag, this.serialize<T>(message), ...args)
  }
}

export namespace Logger {
  export interface Options {
    domain: number
    tag: string
  }
}