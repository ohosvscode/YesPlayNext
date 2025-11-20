import { AxiosResponse } from "@ohos/axios"
import { YpmService } from "../../common/YpmService"

@ObservedV2
export class LoginStatusSync {
  @Trace nickname: string = ""
  @Trace avatarUrl: string = ""

  private readonly ypmService: YpmService

  constructor(ypmService: YpmService) {
    this.ypmService = ypmService
    this.requestLoginStatus()
  }

  @Computed
  get libraryNavigationTitle(): Resource {
    return this.nickname ? $r('app.string.ypm_index_music_with', this.nickname) : $r('app.string.ypm_index_music')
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