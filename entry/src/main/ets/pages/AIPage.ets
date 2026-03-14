import { AISpeakPage } from '../modelView/AispeakPage';

@Entry
@Component
struct AIPage {
  build() {
    Column() {
      // AI对话内容
      AISpeakPage()
        .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.page_background'))
  }
}
