import { AppStorageV2 } from "@kit.ArkUI"
import { AxiosResponse } from "@ohos/axios"
import { Disposable } from "../../common/Disposable"
import { YpmService } from "../../common/YpmService"
import { ObservedCookie } from '../../common/ObservedCookie'

@ComponentV2
struct YpmLogin {
  @Local ypmService: YpmService = AppStorageV2.connect(YpmService)!
  @Local qrCodeKey: string = ""
  private disposableRegistry: Disposable.Registry = new Disposable.Registry(this)
  @Local private navPathStack: NavPathStack | null = null

  build() {
    NavDestination() {
      Column() {
        Text("登录到 YesPlayNext")
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .margin({ top: 44, bottom: 24 })
          .animation({ duration: 200, curve: Curve.EaseInOut })

        Row() {
          QRCode(`https://music.163.com/login?codekey=${this.qrCodeKey}`)
            .color("#335eea")
            .backgroundColor("#eaeffd")
        }.backgroundColor("#eaeffd")
        .padding(26)
        .margin({ bottom: 24 })
        .borderRadius(20)

        Row() {
          Text("打开APP扫码登录").fontSize(20)
        }.justifyContent(FlexAlign.Center)
      }.justifyContent(FlexAlign.Center)
    }.onReady(ctx => this.navPathStack = ctx.pathStack)
    .onShown(async () => {
      if (!await this.requestQrcodeKey()) return
      const timer = setInterval(() => this.requestQrcodeCheck(), 3000)
      this.disposableRegistry.subscriptions.push(
        Disposable.from(() => clearInterval(timer))
      )
    })
    .onHidden(() => this.disposableRegistry.dispose())
  }

  private async requestQrcodeKey() {
    try {
      const qrKey: AxiosResponse = await this.ypmService.requestLoginQrKey()
      if (typeof qrKey.data?.data?.unikey === 'string') this.qrCodeKey = qrKey.data?.data?.unikey
      else return this.getUIContext().getPromptAction().showToast({ message: "无法获取二维码key，请退出此页面重试！" })
      return true
    } catch {
      return this.getUIContext().getPromptAction().showToast({ message: "无法获取二维码key，请退出此页面重试。" })
    }
  }

  private async requestQrcodeCheck(): Promise<void> {
    try {
      const checkResult: AxiosResponse = await this.ypmService.requestLoginQrCheck(this.qrCodeKey)
      switch (checkResult.data?.code) {
        case 800:
          await this.requestQrcodeKey()
          break
        case 803:
          if (typeof checkResult.data?.cookie === 'string') ObservedCookie.getInstanceOrPromptAction(this)?.addCookie(checkResult.data?.cookie)
          this.navPathStack?.pop()
          this.getUIContext().getPromptAction().showToast({ message: "登录成功" })
          this.disposableRegistry.dispose()
          break
        case 801:
        case 802:
          break
        default:
          this.getUIContext().getPromptAction().showToast({ message: "无法获取当前二维码状态，接口错误，请退出此页面重试。" })
      }
    } catch {
      return this.getUIContext().getPromptAction().showToast({ message: "无法获取当前二维码状态，请退出此页面重试。" })
    }
  }
}

@Builder
export function YpmLoginBuilder() {
  YpmLogin()
}