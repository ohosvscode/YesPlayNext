@Entry
@ComponentV2
struct YpmSearch {
  private navPathStack: NavPathStack | null = null
  private param: Map<'keyword', string> | null = null
  @Local private hideTitleBar: boolean = false

  build() {
    NavDestination() {
    }.title("搜索")
    .hideTitleBar(this.hideTitleBar)
    .onReady((context) => {
      this.navPathStack = context.pathStack
      this.param = context.pathInfo.param as Map<'keyword', string>
      if (!this.param?.get("keyword")) this.hideTitleBar = true
    })
  }
}

@Builder
export function YpmSearchBuilder() {
  YpmSearch()
}