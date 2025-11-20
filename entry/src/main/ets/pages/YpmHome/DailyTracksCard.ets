import { arraySample } from "../../utils/sample"
import { triggerHover } from "../../utils/TriggerHover"
import { Disposable } from '../../common/Disposable'
import { ObservedWindow } from "../../common/ObservedWindow"

@ComponentV2
export struct DailyTracksCard {
  @Local private defaultCovers: string[] = [
    'https://p2.music.126.net/0-Ybpa8FrDfRgKYCTJD8Xg==/109951164796696795.jpg',
    'https://p2.music.126.net/QxJA2mr4hhb9DZyucIOIQw==/109951165422200291.jpg',
    'https://p1.music.126.net/AhYP9TET8l-VSGOpWAKZXw==/109951165134386387.jpg',
  ]
  @Local private y: number = 0
  @Local private containerScale: number = 1
  private disposableRegistry: Disposable.Registry = new Disposable.Registry(this)
    .onChange((isClear): void => isClear ? this.startTransform() : void 0)

  build() {
    Column() {
      Flex({ justifyContent: FlexAlign.Center, alignItems: ItemAlign.Center, direction: FlexDirection.Column }) {
        Flex({ justifyContent: ObservedWindow.windowWidth < 1200 ? FlexAlign.Center : FlexAlign.End }) {
          Text("每").fontSize(50).fontWeight(FontWeight.Bold).fontColor("#fff").animation({ duration: 200, curve: Curve.EaseInOut })
          Text("日").fontSize(50).fontWeight(FontWeight.Bold).fontColor("#fff").animation({ duration: 200, curve: Curve.EaseInOut })
        }.animation({ duration: 200, curve: Curve.EaseInOut })

        Flex({ justifyContent: ObservedWindow.windowWidth < 1200 ? FlexAlign.Center : FlexAlign.End }) {
          Text("推").fontSize(50).fontWeight(FontWeight.Bold).fontColor("#fff").animation({ duration: 200, curve: Curve.EaseInOut })
          Text("荐").fontSize(50).fontWeight(FontWeight.Bold).fontColor("#fff").animation({ duration: 200, curve: Curve.EaseInOut })
        }.animation({ duration: 200, curve: Curve.EaseInOut })
      }.width("100%")
      .margin({ right: ObservedWindow.windowWidth < 1200 ? 0 : 70 })
    }.width("100%")
    .backgroundImage(this.imgUrl, { repeat: ImageRepeat.Y })
    .backgroundImageSize(ImageSize.Cover)
    .backgroundImagePosition({ y: this.y })
    .borderRadius(14)
    .scale({ x: this.containerScale, y: this.containerScale })
    .animation({ duration: 200, curve: Curve.EaseInOut })
    .onTouch((event) => {
      if (event.type === TouchType.Down) {
        this.containerScale = 0.95
      } else if (event.type === TouchType.Up) {
        this.containerScale = 1
      }
    })
    .onHover((isHover) => {
      triggerHover(this.getUIContext().getHostContext(), isHover)
      if (isHover) {
        this.containerScale = 0.99
      } else {
        this.containerScale = 1
      }
    })
    .onAppear(() => this.startTransform())
    .onDisAppear(() => this.disposableRegistry.dispose())
  }

  @Computed
  private get imgUrl() {
    return arraySample(this.defaultCovers)
  }

  private startTransform() {
    if (this.disposableRegistry.subscriptions.length > 0) this.disposableRegistry.dispose()
    const intervalTimer = setInterval(() => this.y = this.y - 0.01, 0)
    const timeoutTimer = setTimeout(() => {
      clearInterval(intervalTimer)
      clearTimeout(timeoutTimer)
      this.startTransform()
      this.defaultCovers = this.defaultCovers.reverse()
      this.y = 0
    }, 1000 * 30)

    this.disposableRegistry.subscriptions.push(
      Disposable.from(() => {
        clearInterval(intervalTimer)
        clearTimeout(timeoutTimer)
        this.defaultCovers = this.defaultCovers.reverse()
        this.y = 0
      })
    )
  }
}
