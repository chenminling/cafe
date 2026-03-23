// views/ProfilePage.ets
import { promptAction } from '@kit.ArkUI';

// 定义个人资料数据类型
interface ProfileData {
  avatar: Resource;
  userId: string;
  phone: string;
  nickname: string;
  bio: string;
}

@Component
export default struct ProfilePage {
  // 模拟个人资料数据（添加类型注解）
  private profileData: ProfileData = {
    avatar: $r('app.media.beauty'), // 头像资源
    userId: 'coffee1651224516857',
    phone: '15219209758',
    nickname: '康刘勇',
    bio: '2022与你相约在粤嵌，爱你呦么么哒'
  };

  // 返回回调函数
  private onBackClick: () => void = () => {
    // 这里可以在父组件中覆盖
  };

  build() {
    Column() {
      // ========== 1. 顶部导航栏 ==========
      Row() {
        // 返回按钮
        Text('< 返回')
          .fontSize(16)
          .fontColor($r('app.color.theme_color'))
          .onClick(() => {
            this.onBackClick();
          });

        // 标题
        Text('个人资料')
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .layoutWeight(1)
          .textAlign(TextAlign.Center);

        // 右侧占位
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

      // ========== 3. 资料卡片区域 ==========
      Column() {
        // ---------- 头像行 ----------
        Row() {
          Text('头像')
            .fontSize(15)
            .fontColor('#333333')
            .layoutWeight(1)
            .textAlign(TextAlign.Start);

          Image(this.profileData.avatar)
            .width(50)
            .height(50)
            .borderRadius(25)
            .objectFit(ImageFit.Cover);
        }
        .width('100%')
        .height(80)
        .alignItems(VerticalAlign.Center)

        // ---------- 分隔线 ----------
        Divider()
          .strokeWidth(1)
          .color('#F0F0F0')

        // ---------- 用户id行 ----------
        this.renderInfoItem('用户id', this.profileData.userId)

        // ---------- 手机号行 ----------
        this.renderInfoItem('手机号', this.profileData.phone)

        // ---------- 昵称行 ----------
        this.renderInfoItem('昵称', this.profileData.nickname)

        // ---------- 简介行 ----------
        Row() {
          Text('简介')
            .fontSize(15)
            .fontColor('#333333')
            .layoutWeight(1)
            .textAlign(TextAlign.Start);

          Text(this.profileData.bio)
            .fontSize(15)
            .fontColor('#666666')
            .maxLines(2)
            .textAlign(TextAlign.End);
        }
        .width('100%')
        .height(80)
        .alignItems(VerticalAlign.Center)
      }
      .width('100%')
      .backgroundColor(Color.White)
      .padding({ left: 16, right: 16 })
      // 增加左右边距，从12增加到16或更大
      .margin({ top: -20, left: 16, right: 16 })
      .borderRadius(12)
      .shadow({ radius: 4, color: '#20000000', offsetY: 2 })

      // 占位空间
      Column()
        .width('100%')
        .layoutWeight(1)
        .backgroundColor('#F6F6F6')
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F6F6F6')
  }

  // 通用信息项渲染方法
  @Builder
  renderInfoItem(label: string, value: string) {
    Column() {
      Row() {
        Text(label)
          .fontSize(15)
          .fontColor('#333333')
          .layoutWeight(1)
          .textAlign(TextAlign.Start);

        Text(value)
          .fontSize(15)
          .fontColor('#666666')
          .textAlign(TextAlign.End);
      }
      .width('100%')
      .height(56)
      .alignItems(VerticalAlign.Center)

      Divider()
        .strokeWidth(1)
        .color('#F0F0F0')
    }
    .width('100%')
  }

  // 设置返回回调的方法
  setOnBackClick(callback: () => void) {
    this.onBackClick = callback;
  }
}