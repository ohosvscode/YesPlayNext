import { AppStorageV2 } from "@kit.ArkUI";
import { YpmService } from "../../common/YpmService";
import { AxiosResponse } from "@ohos/axios";
import { ObservedWindow } from "../../common/ObservedWindow";
import { deviceInfo } from "@kit.BasicServicesKit";
import { LoginStatusSync } from "../YpmHome/LoginStatusSync";

@ComponentV2
export struct YpmMusic {
  @Local private readonly ypmService: YpmService = AppStorageV2.connect(YpmService)!
  @Local private nickname: string = ""
  @Local private avatarUrl: string = ""
  @Param @Require loginStatusSync: LoginStatusSync

  build() {
    Column() {
      if (ObservedWindow.windowWidth > 1200 && deviceInfo.deviceType !== 'phone') {
        Row({ space: 10 }) {
          Image(this.avatarUrl)
            .width(44)
            .height(44)
            .objectFit(ImageFit.Cover)
            .aspectRatio(1)
            .borderRadius(999)

          Text(this.loginStatusSync.libraryNavigationTitle)
            .fontSize(44)
            .fontWeight(FontWeight.Bold)
        }.justifyContent(FlexAlign.Center)
      }
    }.onAppear(() => this.requestLoginStatus())
    .justifyContent(FlexAlign.Start)
    .alignItems(HorizontalAlign.Start)
    .width("100%")
    .height("100%")
    .constraintSize({ maxWidth: 1100 })
  }

  private async requestLoginStatus() {
    const loginStatus: AxiosResponse = await this.ypmService.requestLoginStatus()
    if (typeof loginStatus.data !== 'object' || !loginStatus.data) return
    if (typeof loginStatus.data.data !== 'object' || !loginStatus.data.data) return
    if (typeof loginStatus.data.data.profile !== 'object' || !loginStatus.data.data.profile) return
    this.nickname = loginStatus.data.data.profile.nickname
    this.avatarUrl = loginStatus.data.data.profile.avatarUrl
  }
}