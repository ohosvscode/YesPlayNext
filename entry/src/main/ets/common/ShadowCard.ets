import { uiEffect } from "@kit.ArkGraphics2D"
import { url } from "@kit.ArkTS"
import { triggerHover } from "../utils/TriggerHover"

@ReusableV2
@ComponentV2
export struct ShadowCard {
  @Param picUrl: string = ""
  @Param name: string = ""
  @Param radius: number = 10
  @Param space: number = 10
  @Local private backgroundImageOpacity: number = 0
  @Local private imageScale: number = 1

  build() {
    Column(this) {
      Stack() {
        Image(this.imgUrl)
          .borderRadius(this.radius)
          .aspectRatio(1)
          .objectFit(ImageFit.Cover)
          .offset({ bottom: -20 })
          .foregroundFilter(uiEffect.createFilter().blur(30))
          .opacity(this.backgroundImageOpacity)
          .scale({ x: this.imageScale - 0.1, y: this.imageScale - 0.1 })
          .animation({ duration: 200, curve: Curve.EaseInOut })

        Image(this.imgUrl)
          .borderRadius(this.radius)
          .aspectRatio(1)
          .objectFit(ImageFit.Cover)
          .scale({ x: this.imageScale, y: this.imageScale })
          .animation({ duration: 200, curve: Curve.EaseInOut })
      }.aspectRatio(1)

      Row() {
        Text(this.name)
          .ellipsisMode(EllipsisMode.END)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .maxLines(2)
          .fontSize(16)
      }
    }
    .onTouch((event) => {
      if (event.type === TouchType.Down) {
        this.backgroundImageOpacity = 0.55
        this.imageScale = 0.95
      } else if (event.type === TouchType.Up) {
        this.backgroundImageOpacity = 0
        this.imageScale = 1
      }
    })
    .onHover((isHover) => {
      triggerHover(this.getUIContext().getHostContext(), isHover)
      if (isHover) {
        this.backgroundImageOpacity = 0.5
      } else {
        this.backgroundImageOpacity = 0
      }
    })
  }

  @Computed
  private get imgUrl() {
    try {
      const parsedUrl: url.URL = url.URL.parseURL(this.picUrl)
      parsedUrl.params.set('param', '256y256')
      return parsedUrl.toString()
    } catch {
      return this.picUrl + `?param=256y256`
    }
  }
}