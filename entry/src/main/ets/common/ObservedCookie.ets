import { preferences } from "@kit.ArkData"
import { AsyncLogger, SyncLogger } from "./LoggerDecorator"

@ObservedV2
export class ObservedCookie {
  private static readonly cookieStorageName = 'YesPlayNext_Cookie_Storage' /** @type {Array<string>} */
  private static readonly currentCookieStorageName = 'YesPlayNext_Current_Cookie_Storage' /** @type {number} */
  private preference: preferences.Preferences
  private static instance: ObservedCookie

  private constructor(preference: preferences.Preferences) {
    this.preference = preference
    const cookie = this.getCurrentCookie()
    if (cookie) ObservedCookie.currentCookie = cookie
  }

  @Trace static currentCookie: string = ""

  @SyncLogger
  static getInstance(preference?: preferences.Preferences): ObservedCookie | undefined {
    if (ObservedCookie.instance) return ObservedCookie.instance
    if (!preference) return
    ObservedCookie.instance = new ObservedCookie(preference)
    return ObservedCookie.instance
  }

  @SyncLogger
  static getInstanceOrPromptAction(component: CustomComponent): ObservedCookie | undefined {
    if (ObservedCookie.instance) return ObservedCookie.instance
    component.getUIContext().getPromptAction().showToast({ message: "无法获取ObservedCookie实例。" })
    return
  }

  @SyncLogger
  static getCookieStorageName() {
    return ObservedCookie.cookieStorageName
  }

  @SyncLogger
  getPreference(): preferences.Preferences {
    return this.preference
  }

  @SyncLogger
  getAllCookies(): string[] {
    try {
      const preference = this.getPreference()
      const value = preference.getSync(ObservedCookie.cookieStorageName, '[]')
      if (typeof value !== 'string') return []
      return JSON.parse(value)
    } catch (e) {
      throw e as Error
    }
  }

  @SyncLogger
  getCurrentCookieIndex(): number | undefined {
    try {
      const preference = this.getPreference()
      const value = preference.getSync(ObservedCookie.currentCookieStorageName, -1)
      if (typeof value !== 'number' || value < 0) return
      return value
    } catch (e) {
      throw e as Error
    }
  }

  @SyncLogger
  getCurrentCookie(): string | undefined {
    const cookies = this.getAllCookies()
    const index = this.getCurrentCookieIndex()
    if (typeof index !== 'number') return
    const cookie = cookies[index]
    if (typeof cookie !== 'string') return ''
    return cookie
  }

  @AsyncLogger
  async addCookie(value: string): Promise<boolean> {
    const cookies = this.getAllCookies()
    cookies.push(value)
    const preference = this.getPreference()
    await preference.put(ObservedCookie.cookieStorageName, JSON.stringify(cookies))
    await this.switchCookie(cookies.length - 1)
    await preference.flush()
    return true
  }

  @AsyncLogger
  async switchCookie(index: number): Promise<boolean> {
    const cookies = this.getAllCookies()
    const currentIndex = this.getCurrentCookieIndex()
    if (typeof index !== 'number') return false
    if (currentIndex === index) return false
    const cookie = cookies[index]
    if (typeof cookie !== 'string') return false
    const preference = this.getPreference()
    await preference.put(ObservedCookie.currentCookieStorageName, index)
    await preference.flush()
    ObservedCookie.currentCookie = cookie
    return true
  }

  @AsyncLogger
  async removeCookie(index: number): Promise<boolean> {
    if (typeof index !== 'number' || index < 0) return false
    const cookies = this.getAllCookies()
    if (index >= cookies.length) return false
    const currentIndex = this.getCurrentCookieIndex()
    const preference = this.getPreference()
    cookies.splice(index, 1)
    await preference.put(ObservedCookie.cookieStorageName, JSON.stringify(cookies))
    if (typeof currentIndex === 'number') {
      if (currentIndex === index) {
        cookies.length > 0 
          ? await this.switchCookie(0)
          : await preference.delete(ObservedCookie.currentCookieStorageName)
      } else if (currentIndex > index) {
        await this.switchCookie(currentIndex - 1)
      }
    }
    await preference.flush()
    return true
  }
}