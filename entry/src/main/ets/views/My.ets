// views/My.ets
import { router, promptAction } from '@kit.ArkUI';
import { getStorage } from '../utils/storage';
import { findAccountInfo, findMy } from '../api/api';
import { AccountInfoResponse, MyInfoResponse } from '../model/model';
import { http } from '@kit.NetworkKit';
import ProfilePage from './ProfilePage';
import MyCollection from './MyCollection';
import AddressManager from './AddressManager';
import SecurityCenter from './SecurityCenter';

// 定义菜单项类型
interface MenuItem {
  title: string;
  route?: string;
}

@Component
export default struct My {
  @State userName: string = '';
  @State userBio: string = '';
  @State userAvatar: Resource = $r('app.media.beauty');
  @State showProfilePage: boolean = false;
  @State isLoading: boolean = true;
  @State showCollectionPage: boolean = false;
  @State showAddressManager: boolean = false;
  @State showSecurityCenter: boolean = false;
  @State isLoggedIn: boolean = false; // 添加登录状态变量

  // 顶部背景图
  private topBgImage: Resource = $r('app.media.tree');

  // 菜单项数据
  private menuItems: MenuItem[] = [
    { title: '个人资料', route: '' },
    { title: '我的订单', route: '' },
    { title: '我的收藏', route: '' },
    { title: '地址管理', route: '' },
    { title: '安全中心', route: '' }
  ];

  aboutToAppear() {
    // 检查登录状态
    const token = getStorage('user_token') as string;
    this.isLoggedIn = !!(token && token.trim().length > 0);

    if (this.isLoggedIn) {
      this.loadProfile();
    } else {
      console.info('🔥My页面：未检测到登录token');
      this.isLoading = false;
      this.userName = '';
      this.userBio = '';
    }
  }

  /* 加载个人资料 */
  private async loadProfile(): Promise<void> {
    const token = getStorage('user_token') as string;
    if (!token || token.trim().length === 0) {
      this.isLoggedIn = false;
      this.isLoading = false;
      this.userName = '';
      this.userBio = '';
      return;
    }

    this.isLoading = true;
    try {
      await this.loadMyInfo(token);
      await this.loadAccountInfo(token);
    } catch (error) {
      console.error('加载用户信息失败:', error);
      promptAction.showToast({ message: '获取资料失败' });
    } finally {
      this.isLoading = false;
    }
  }

  /* 加载「我的页面」信息 */
  private async loadMyInfo(token: string): Promise<void> {
    try {
      const res: http.HttpResponse = await findMy(token);
      const rst = res.result as MyInfoResponse;

      if (rst.code === 20000 || rst.code === 200) {
        const userData = rst.data;

        if (userData) {
          if (userData.nickname) this.userName = userData.nickname;
          if (userData.signature) this.userBio = userData.signature;
          console.info('我的页面信息加载成功:', userData);
        }
      } else {
        console.warn('我的页面接口返回异常:', rst);
      }
    } catch (error) {
      console.error('加载我的页面信息失败:', error);
    }
  }

  /* 加载「个人资料」详情 */
  private async loadAccountInfo(token: string): Promise<void> {
    try {
      const res: http.HttpResponse = await findAccountInfo(token);
      const rst = res.result as AccountInfoResponse;

      if (rst.code === 20000 || rst.code === 200) {
        const userData = rst.result;

        if (userData) {
          if (!this.userName && userData.nickname) this.userName = userData.nickname;
          if (!this.userBio && userData.desc) this.userBio = userData.desc;
          console.info('个人资料加载成功:', userData);
        }
      } else {
        console.warn('个人资料接口返回异常:', rst);
      }
    } catch (error) {
      console.error('加载个人资料失败:', error);
    }
  }

  private goToProfilePage(): void {
    const token = getStorage('user_token') as string;
    if (token && token.length > 10) {
      this.showProfilePage = true;
    } else {
      promptAction.showToast({ message: '请先登录' });
      router.pushUrl({ url: 'pages/LoginPage' });
    }
  }

  private goToOrderPage(): void {
    const token = getStorage('user_token') as string;
    if (token && token.length > 10) {
      router.pushUrl({
        url: 'pages/OrderPage',
        params: {
          refresh: 'false',
          fromMyPage: 'true'
        }
      });
    } else {
      promptAction.showToast({ message: '请先登录' });
      router.pushUrl({ url: 'pages/LoginPage' });
    }
  }

  private goToCollectionPage(): void {
    const token = getStorage('user_token') as string;
    if (token && token.length > 10) {
      this.showCollectionPage = true;
    } else {
      promptAction.showToast({ message: '请先登录' });
      router.pushUrl({ url: 'pages/LoginPage' });
    }
  }

  private goToAddressManager(): void {
    const token = getStorage('user_token') as string;
    if (token && token.length > 10) {
      this.showAddressManager = true;
    } else {
      promptAction.showToast({ message: '请先登录' });
      router.pushUrl({ url: 'pages/LoginPage' });
    }
  }

  private goToSecurityCenter(): void {
    const token = getStorage('user_token') as string;
    if (token && token.length > 10) {
      this.showSecurityCenter = true;
    } else {
      promptAction.showToast({ message: '请先登录' });
      router.pushUrl({ url: 'pages/LoginPage' });
    }
  }

  private onMenuItemClick(item: MenuItem, index: number): void {
    const token = getStorage('user_token') as string;
    if (!token || token.length <= 10) {
      promptAction.showToast({ message: '请先登录' });
      router.pushUrl({ url: 'pages/LoginPage' });
      return;
    }

    if (item.title === '个人资料') {
      this.goToProfilePage();
    } else if (item.title === '我的订单') {
      this.goToOrderPage();
    } else if (item.title === '我的收藏') {
      this.goToCollectionPage();
    } else if (item.title === '地址管理') {
      this.goToAddressManager();
    } else if (item.title === '安全中心') {
      this.goToSecurityCenter();
    } else {
      promptAction.showToast({ message: `${item.title}功能开发中` });
    }
  }

  build() {
    if (this.showProfilePage) {
      ProfilePage({
        onBackClick: () => {
          this.showProfilePage = false;
        }
      })
    } else if (this.showCollectionPage) {
      MyCollection({
        onBackClick: () => {
          this.showCollectionPage = false;
        }
      })
    } else if (this.showAddressManager) {
      AddressManager({
        onClose: () => {
          this.showAddressManager = false;
        }
      })
    } else if (this.showSecurityCenter) {
      SecurityCenter({
        onClose: () => {
          this.showSecurityCenter = false;
        }
      })
    } else {
      Column() {
        Column()
          .width('100%')
          .height(40)

        Image(this.topBgImage)
          .width('100%')
          .height(160)
          .objectFit(ImageFit.Cover)

        Column() {
          // 使用 @State 变量判断登录状态
          if (!this.isLoggedIn) {
            // 未登录状态
            Column() {
              Image(this.userAvatar)
                .width(80)
                .height(80)
                .borderRadius(40)
                .border({ width: 3, color: Color.White })
                .objectFit(ImageFit.Cover)
                .margin({ top: -10 })

              Column() {
                Text('未登录')
                  .fontSize(22)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#999')
                  .textAlign(TextAlign.Start)
                  .width('100%')
                  .margin({ top: 12 });

                Text('点击登录查看个人资料')
                  .fontSize(14)
                  .fontColor($r('app.color.theme_color'))
                  .width('100%')
                  .textAlign(TextAlign.Start)
                  .margin({ top: 8 })
                  .onClick(() => {
                    router.pushUrl({ url: 'pages/LoginPage' });
                  });
              }
              .margin({ left: 24 })
              .layoutWeight(1)
              .alignItems(HorizontalAlign.Start)
            }
            .width('100%')
            .padding({ left: 24, right: 24 })
            .margin({ top: 40, bottom: 20 })
          } else if (this.isLoading) {
            // 加载中状态
            Row() {
              LoadingProgress()
                .width(30)
                .height(30)
                .color($r('app.color.theme_color'))
              Text('加载中...')
                .fontSize(14)
                .fontColor('#666666')
                .margin({ left: 12 })
            }
            .width('100%')
            .height(140)
            .justifyContent(FlexAlign.Center)
          } else {
            // 已登录状态
            Row() {
              Image(this.userAvatar)
                .width(80)
                .height(80)
                .borderRadius(40)
                .border({ width: 3, color: Color.White })
                .objectFit(ImageFit.Cover)
                .margin({ top: -10 })

              Column() {
                Text(this.userName || '未设置昵称')
                  .fontSize(22)
                  .fontWeight(FontWeight.Bold)
                  .fontColor($r('app.color.theme_color'))
                  .textAlign(TextAlign.Start)
                  .width('100%');

                Text(this.userBio || '暂无个性签名')
                  .fontSize(14)
                  .fontColor('#666666')
                  .maxLines(2)
                  .width('100%')
                  .textAlign(TextAlign.Start)
                  .margin({ top: 18 });
              }
              .margin({ left: 24 })
              .layoutWeight(1)
              .alignItems(HorizontalAlign.Start)
            }
            .width('100%')
            .padding({ left: 24, right: 24 })
            .margin({ top: 40, bottom: 20 })
          }

          Divider()
            .strokeWidth(1)
            .color('#E5E5E5')
            .margin({ left: 16, right: 16 })

          Column() {
            ForEach(this.menuItems, (item: MenuItem, index: number) => {
              Column() {
                Row() {
                  Text(item.title)
                    .fontSize(16)
                    .fontWeight(FontWeight.Medium)
                    .fontColor('#333333')
                    .layoutWeight(1)
                    .textAlign(TextAlign.Start);

                  Text('>')
                    .fontSize(18)
                    .fontColor('#999999');
                }
                .width('100%')
                .height(56)
                .padding({ left: 16, right: 16 })

                if (index < this.menuItems.length - 1) {
                  Divider()
                    .strokeWidth(1)
                    .color('#E5E5E5')
                    .margin({ left: 16, right: 16 });
                }
              }
              .width('100%')
              .onClick(() => {
                this.onMenuItemClick(item, index);
              });
            })
          }
          .width('100%')
        }
        .width('100%')
        .backgroundColor('rgba(255, 255, 255, 0.75)')
        .margin({ top: -80, left: 8, right: 8 })
        .borderRadius(12)
        .shadow({ radius: 8, color: '#00000010', offsetX: 0, offsetY: 2 })

        Column()
          .width('100%')
          .layoutWeight(1)
          .backgroundColor('#F6F6F6')
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#F6F6F6')
    }
  }
}