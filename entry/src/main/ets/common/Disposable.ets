import { nanoid } from "../utils/nanoid"
import { Logger } from "./Logger"

export interface Disposable<T> {
  /**
   * Dispose some resources.
   *
   * @returns {T} Can custom.
   */
  dispose(): T
}

export namespace Disposable {
  export type DisposeFn<T> = () => T

  class InternalDisposable<T> implements Disposable<T> {
    private disposeFn: DisposeFn<T>
    constructor(dispose: DisposeFn<T>) {
      this.disposeFn = dispose
    }

    dispose(): T {
      return this.disposeFn()
    }
  }

  export function from<T>(fn: () => T): Disposable<T> {
    return new InternalDisposable(fn)
  }

  class Subscription<T> extends Array<Disposable<T>> {
    private logger: Logger
    private registryId: string
    private changeCallback: Set<(isClear: boolean) => void>
    private instance?: Object
    constructor(logger: Logger, registryId: string, changeCallback: Set<(isClear: boolean) => void>, instance?: Object) {
      super()
      this.logger = logger
      this.registryId = registryId
      this.changeCallback = changeCallback
      this.instance = instance
    }

    push(...items: Disposable<T>[]): number {
      const newLength = super.push(...items)
      this.logger.info(`🎁 DisposableRegistry ${this.registryId}${this.instance ? ` in ${this.instance.constructor.name}` : ``} add an disposable, current total count: ${this.length}.`)
      this.changeCallback.forEach((fn) => fn(false))
      return newLength
    }
  }

  export class Registry<T = ESObject> implements Disposable<Promise<void>> {
    subscriptions: Subscription<T>
    private readonly logger = new Logger()
    private readonly registryId = nanoid(5)
    private readonly changeCallback = new Set<(isClear: boolean) => void>()
    private readonly instance?: Object

    constructor(instance?: Object) {
      this.instance = instance
      this.subscriptions = new Subscription(this.logger, this.registryId, this.changeCallback, this.instance)
      this.logger.info(instance ? `🎁 DisposableRegistry ${this.registryId} created in ${instance.constructor.name}.` : `🎁 DisposableRegistry ${this.registryId} created.`)
    }

    async dispose(): Promise<void> {
      const promises = await Promise.allSettled(
        this.subscriptions.map((disposable: Disposable<ESObject>): ESObject => disposable.dispose())
      )
      this.subscriptions = new Subscription(this.logger, this.registryId, this.changeCallback, this.instance)
      this.changeCallback.forEach((fn) => fn(true))
      this.logger.info(`🎁 DisposableRegistry ${this.registryId}${this.instance ? ` in ${this.instance.constructor.name}` : ``} is disposed, current count: ${this.subscriptions.length}, status: ${promises.map((prom) => prom.status)}`)
    }

    onChange<T>(callback: (isClear: boolean) => T) {
      this.changeCallback.add(callback)
      return this
    }
  }
}