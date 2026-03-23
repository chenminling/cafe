import { router, promptAction } from '@kit.ArkUI';
import { findAllLike } from '../api/api';
import { productItem, LikeListResponse } from '../model/model';
import { getStorage } from '../utils/storage';
import emitter from '@ohos.events.emitter';
import { http } from '@kit.NetworkKit';

@Component
export default struct MyCollection {
  @State collectionList: productItem[] = [];
  private user_token: string = '';
  // ✅ 声明类型
  private onBackClick: () => void = () => {
    // 这里可以在父组件中覆盖
  };

  aboutToAppear() {
    this.user_token = getStorage('user_token') as string;
    console.info('🔥token', this.user_token);
    this.loadCollection();

    // 监听收藏变化事件（事件ID：1001）- 与详情页对应
    const eventId = "COLLECTION_CHANGED_1001"; // 改为字符串类型
    emitter.on(eventId, (eventData: emitter.EventData) => {
      console.info('🔥收到收藏变化事件', eventData);
      // 延迟一点刷新，确保数据已更新
      setTimeout(() => {
        this.loadCollection();
      }, 300);
    });
  }

  // 页面显示时触发（返回即刷新）
  onPageShow() {
    this.loadCollection();
  }

  // 页面隐藏时触发（取消事件监听）
  onPageHide() {
    // 取消事件监听
    const eventId = "COLLECTION_CHANGED_1001";
    emitter.off(eventId);
  }


  private loadCollection() {
    findAllLike(this.user_token).then((res: http.HttpResponse) => {
      const data = res.result as LikeListResponse;

      console.info('🔥收藏列表加载', data.result?.length);
      this.collectionList = data.result ?? [];

      if (data.code === 2000) {   // 注意是 2000
        this.collectionList = data.result ?? [];
      } else {
        promptAction.showToast({ message: data.msg ?? '获取收藏失败' });
      }
    }).catch((err: Error) => {
      console.error('🔥findAllLike 异常', err);
    });
  }

  build() {
    Column() {
      // ========== 1. 顶部导航栏 ==========
      Row() {
        Text('< 返回')
          .fontSize(16)
          .fontColor($r('app.color.theme_color'))
          .onClick(() => {
            this.onBackClick();
          });
        Text('我的收藏')
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .layoutWeight(1)
          .textAlign(TextAlign.Center);
        Blank();
      }
      .width('100%')
      .height(56)
      .padding({ left: 16, right: 16 })
      .backgroundColor(Color.White)

      // ========== 2. 蓝色顶部背景 ==========
      Row()
        .width('100%')
        .height(60)
        .backgroundColor($r('app.color.theme_color'))

      // ========== 3. 商品列表区域 ==========
      Scroll() {
        if (this.collectionList.length === 0) {
          // 空状态
          Column() {
            Image($r('app.media.beauty'))
              .width(120)
              .height(120)
              .opacity(0.6)
            Text('暂无收藏商品')
              .fontSize(16)
              .fontColor('#999')
              .margin({ top: 16 })
          }
          .width('100%')
          .height(300)
          .justifyContent(FlexAlign.Center)
          .alignItems(HorizontalAlign.Center)
        } else {
          Flex({
            wrap: FlexWrap.Wrap // 定义如何换行，跟菜单页面保持一致
          }) {
            ForEach(this.collectionList, (item: productItem, index: number) => {
              // 每个商品卡片 - 跟菜单页面的样式保持一致
              Column() {
                // 商品图片 - 跟菜单页面相同尺寸和边距
                Image(item.smallImg)
                  .width('100%')
                  .height(110)
                  .margin({ bottom: 10 })
                  .objectFit(ImageFit.Cover)

                // 商品名称 - 跟菜单页面相同的字体大小
                Text(item.name)
                  .fontSize(18)
                  .maxLines(1)
                  .textAlign(TextAlign.Start)
                  .width('100%')

                // 英文名称 - 跟菜单页面相同的样式
                Text(item.enname)
                  .fontColor($r('app.color.unselected_text_color'))
                  .fontSize(12)
                  .maxLines(1)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
                  .textAlign(TextAlign.Start)
                  .width('100%')

                // 价格行（移除删除按钮，因为收藏/取消在详情页操作）
                Row() {
                  // 价格 - 跟菜单页面相同的红色
                  Text(`¥${item.price}`)
                    .fontColor(Color.Red)
                    .fontSize(14)
                    .layoutWeight(1)
                    .textAlign(TextAlign.Start)

                  // 热卖标签（如果有）
                  if (item.isHot === 1) {
                    Text('热卖')
                      .fontSize(12)
                      .fontColor(Color.White)
                      .backgroundColor('#FF4E4E')
                      .padding({ left: 4, right: 4, top: 2, bottom: 2 })
                  }
                }
                .width('100%')
              }
              .width('calc(50% - 10vp)') // 跟菜单页面相同的宽度计算方式
              .margin({
                left: 5,
                right: 5,
                bottom: 10
              })
              .padding({ left: 10, right: 10, bottom: 10 })
              .alignItems(HorizontalAlign.Start) // 交叉轴左对齐，跟菜单页面一样
              .backgroundColor(Color.White)
              .onClick(() => {
                // 跳转到商品详情页
                router.pushUrl({
                  url: 'pages/DetailPage',
                  params: { pid: item.pid }
                });
              })
            })
          }
          .padding({ left: 5, right: 5, top: 10 })
        }
      }
      .layoutWeight(1)
      .backgroundColor('#F6F6F6')
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F6F6F6')
  }

  setOnBackClick(callback: () => void) {
    this.onBackClick = callback;
  }
}