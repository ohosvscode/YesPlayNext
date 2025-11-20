import { nanoid } from '../utils/nanoid';
import { Logger } from './Logger';

function safeStringify<T extends object>(value: T) {
  try {
    return JSON.stringify(value)
  } catch {
    return `Cannot JSON.stringify the argument.`
  }
}

export function AsyncLogger(target: Object, key: string, descriptor: TypedPropertyDescriptor<(...args: ESObject[]) => Promise<ESObject>>) {
  const originalMethod = descriptor.value
  const logger = new Logger({ tag: 'YesPlayNext-AsyncLogger' })

  descriptor.value = async function (...args: Object[]) {
    const traceId = nanoid(5)
    try {
      logger.info(`📔 AsyncLogger-${traceId} [${target.constructor?.name}.${key}] args: ${args.length ? safeStringify(args) : 'none'}`)
      const result: Object = await originalMethod.call(this, ...args)
      logger.info(`📔 AsyncLogger-${traceId} [${target.constructor?.name}.${key}] returned: ${safeStringify(result)}`)
      return result
    } catch (e) {
      logger.error(`📔 AsyncLogger-${traceId} [${target.constructor?.name}.${key}] name: ${e?.constructor?.name ?? 'unknown'} code: ${e?.code ?? 'unknown'} message: ${e?.message ?? 'unknown'} throwed: ${safeStringify(e)}`)
      throw e as Error
    }
  }
  return descriptor
}

export function SyncLogger(target: Object, key: string, descriptor: TypedPropertyDescriptor<(...args: ESObject[]) => ESObject>) {
  const originalMethod = descriptor.value
  const logger = new Logger({ tag: 'YesPlayNext-Logger' })

  descriptor.value = function (...args: Object[]) {
    const traceId = nanoid(5)
    try {
      logger.info(`📔 SyncLogger-${traceId} [${target.constructor?.name}.${key}] args: ${args.length ? safeStringify(args) : 'none'}`)
      const result: Object = originalMethod.call(this, ...args)
      logger.info(`📔 SyncLogger-${traceId} [${target.constructor?.name}.${key}] returned: ${safeStringify(result)}`)
      return result
    } catch (e) {
      logger.error(`📔 SyncLogger-${traceId} [${target.constructor?.name}.${key}] name: ${e?.constructor?.name ?? 'unknown'} code: ${e?.code ?? 'unknown'} message: ${e?.message ?? 'unknown'} throwed: ${safeStringify(e)}`)
      throw e as Error
    }
  }
  return descriptor
}