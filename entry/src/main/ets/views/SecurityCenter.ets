// components/SecurityCenter.ets
import { router, promptAction } from '@kit.ArkUI';
import { getStorage, removeStorage } from '../utils/storage';
import { logout, updatePassword, destroyAccount } from '../api/api';
import { CommonResponse } from '../model/model';

@Component
export default struct SecurityCenter {
  // 关闭组件的回调（供父组件调用）
  private onClose: () => void = () => {};
  // 用户token
  private user_token: string = getStorage('user_token') as string;

  // 修改密码相关状态
  @State showChangePassword: boolean = false;
  @State oldPassword: string = '';
  @State newPassword: string = '';
  @State confirmPassword: string = '';
  @State isChangingPassword: boolean = false;

  // 注销账号相关状态
  @State showDestroyAccount: boolean = false;
  @State destroyConfirm: string = '';

  // 退出登录状态
  @State isLoggingOut: boolean = false;
  @State isDestroyingAccount: boolean = false;

  aboutToAppear() {
    console.info('🔥SecurityCenter aboutToAppear 触发');
    if (!this.user_token) {
      promptAction.showToast({ message: '请先登录' });
      this.onClose();
    }
  }

  build() {
    Column() {
      // ========== 1. 顶部导航栏 ==========
      Row() {
        Text('< 返回')
          .fontSize(16)
          .fontColor($r('app.color.theme_color'))
          .onClick(() => this.onClose());
        Text('安全中心')
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .layoutWeight(1)
          .textAlign(TextAlign.Center);
        Blank();
      }
      .width('100%')
      .height(56)
      .padding({ left: 16, right: 16 })
      .backgroundColor(Color.White);

      // ========== 2. 蓝色顶部背景 ==========
      Column() {
        // 蓝色背景区域
        Row()
          .width('100%')
          .height(80) // 增加高度让卡片覆盖更多
          .backgroundColor($r('app.color.theme_color'));

        // 安全设置卡片（覆盖在蓝色背景上）
        Column() {

          // 修改密码选项
          Column() {
            Row() {
              Text('修改密码')
                .fontSize(16)
                .fontColor('#333')
                .layoutWeight(1);

              Text('>')
                .fontSize(18)
                .fontColor('#999');
            }
            .width('100%')
            .height(50)
            .padding({ left: 16, right: 16 })
          }
          .onClick(() => {
            this.showChangePassword = true;
          });

          // 分隔线
          Divider()
            .strokeWidth(1)
            .color('#f0f0f0')
            .margin({ left: 16, right: 16 });

          // 注销账号选项
          Column() {
            Row() {
              Text('注销账号')
                .fontSize(16)
                .fontColor('#333')
                .layoutWeight(1);

              Text('>')
                .fontSize(18)
                .fontColor('#999');
            }
            .width('100%')
            .height(50)
            .padding({ left: 16, right: 16 })
          }
          .onClick(() => {
            this.showDestroyAccount = true;
          });
        }
        .backgroundColor(Color.White)
        .borderRadius(12)
        .margin({ left: 16, right: 16, top: -30 }) // 负边距向上移动，覆盖蓝色背景
        .shadow({ radius: 8, color: '#00000010', offsetX: 0, offsetY: 2 })
      }

      // ========== 3. 功能列表区域 ==========
      Scroll() {
        Column() {
          // 退出登录按钮区域
          Column() {
            Button('退出登录', { type: ButtonType.Normal })
              .width('90%')
              .height(50)
              .backgroundColor($r('app.color.theme_color'))
              .fontColor(Color.White)
              .borderRadius(25)
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .onClick(() => {
                this.showLogoutDialog();
              })
              .margin({ top: 30, bottom: 20 });
          }
          .width('100%')
          .alignItems(HorizontalAlign.Center)
        }
        .margin({ top: 60 }) // 给卡片留出空间
      }
      .layoutWeight(1)
      .backgroundColor('#F6F6F6');

      // ========== 4. 修改密码弹窗 ==========
      if (this.showChangePassword) {
        this.changePasswordDialog();
      }

      // ========== 5. 注销账号弹窗 ==========
      if (this.showDestroyAccount) {
        this.destroyAccountDialog();
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F6F6F6');
  }

  // 修改密码弹窗
  @Builder
  changePasswordDialog() {
    Column() {
      // 遮罩层
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0,0,0,0.5)')
        .onClick(() => {
          if (!this.isChangingPassword) {
            this.showChangePassword = false;
          }
        });

      // 弹窗内容
      Column() {
        // 标题
        Row() {
          Text('修改密码')
            .fontSize(18)
            .fontWeight(FontWeight.Medium);
          Blank();
          Text('✕')
            .fontSize(20)
            .onClick(() => {
              if (!this.isChangingPassword) {
                this.showChangePassword = false;
              }
            });
        }
        .width('100%')
        .padding(16);

        // 旧密码输入框
        TextInput({ placeholder: '请输入旧密码', text: $$this.oldPassword })
          .width('90%')
          .height(44)
          .backgroundColor('#f8f8f8')
          .borderRadius(4)
          .padding({ left: 12, right: 12 })
          .type(InputType.Password)
          .margin({ bottom: 12 });

        // 新密码输入框
        TextInput({ placeholder: '请输入新密码', text: $$this.newPassword })
          .width('90%')
          .height(44)
          .backgroundColor('#f8f8f8')
          .borderRadius(4)
          .padding({ left: 12, right: 12 })
          .type(InputType.Password)
          .margin({ bottom: 12 });

        // 确认新密码输入框
        TextInput({ placeholder: '请确认新密码', text: $$this.confirmPassword })
          .width('90%')
          .height(44)
          .backgroundColor('#f8f8f8')
          .borderRadius(4)
          .padding({ left: 12, right: 12 })
          .type(InputType.Password)
          .margin({ bottom: 20 });

        // 按钮区域
        Row() {
          Button('取消')
            .width('40%')
            .height(44)
            .backgroundColor('#f0f0f0')
            .fontColor('#333')
            .borderRadius(8)
            .enabled(!this.isChangingPassword)
            .onClick(() => {
              if (!this.isChangingPassword) {
                this.showChangePassword = false;
                this.resetPasswordForm();
              }
            });

          Button('确认修改')
            .width('40%')
            .height(44)
            .backgroundColor($r('app.color.theme_color'))
            .fontColor(Color.White)
            .borderRadius(8)
            .margin({ left: 12 })
            .enabled(!this.isChangingPassword)
            .onClick(() => {
              this.doChangePassword();
            });
        }
        .width('100%')
        .justifyContent(FlexAlign.Center)
        .padding({ bottom: 20 });
      }
      .width('90%')
      .backgroundColor(Color.White)
      .borderRadius(12)
      .position({ x: '5%', y: '20%' });
    }
    .width('100%')
    .height('100%')
    .position({ x: 0, y: 0 });
  }

  // 注销账号弹窗
  @Builder
  destroyAccountDialog() {
    Column() {
      // 遮罩层
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0,0,0,0.5)')
        .onClick(() => {
          if (!this.isDestroyingAccount) {
            this.showDestroyAccount = false;
          }
        });

      // 弹窗内容
      Column() {
        // 标题
        Row() {
          Text('注销账号')
            .fontSize(18)
            .fontWeight(FontWeight.Medium);
          Blank();
          Text('✕')
            .fontSize(20)
            .onClick(() => {
              if (!this.isDestroyingAccount) {
                this.showDestroyAccount = false;
              }
            });
        }
        .width('100%')
        .padding(16);

        // 警告提示
        Text('账号注销后，所有数据将被永久删除且无法恢复，请谨慎操作！')
          .fontSize(14)
          .fontColor('#FF4E4E')
          .width('90%')
          .margin({ bottom: 16 });

        // 确认输入框
        TextInput({ placeholder: '请输入"确认注销"以继续', text: $$this.destroyConfirm })
          .width('90%')
          .height(44)
          .backgroundColor('#f8f8f8')
          .borderRadius(4)
          .padding({ left: 12, right: 12 })
          .margin({ bottom: 20 });

        // 按钮区域
        Row() {
          Button('取消')
            .width('40%')
            .height(44)
            .backgroundColor('#f0f0f0')
            .fontColor('#333')
            .borderRadius(8)
            .enabled(!this.isDestroyingAccount)
            .onClick(() => {
              if (!this.isDestroyingAccount) {
                this.showDestroyAccount = false;
                this.destroyConfirm = '';
              }
            });

          Button('确认注销')
            .width('40%')
            .height(44)
            .backgroundColor('#FF4E4E')
            .fontColor(Color.White)
            .borderRadius(8)
            .margin({ left: 12 })
            .enabled(!this.isDestroyingAccount)
            .onClick(() => {
              this.doDestroyAccount();
            });
        }
        .width('100%')
        .justifyContent(FlexAlign.Center)
        .padding({ bottom: 20 });
      }
      .width('90%')
      .backgroundColor(Color.White)
      .borderRadius(12)
      .position({ x: '5%', y: '20%' });
    }
    .width('100%')
    .height('100%')
    .position({ x: 0, y: 0 });
  }

  // 修改密码逻辑
  private async doChangePassword() {
    // 验证输入
    if (!this.oldPassword || this.oldPassword.trim().length === 0) {
      promptAction.showToast({ message: '请输入旧密码' });
      return;
    }

    if (!this.newPassword || this.newPassword.trim().length === 0) {
      promptAction.showToast({ message: '请输入新密码' });
      return;
    }

    if (this.newPassword.length < 6) {
      promptAction.showToast({ message: '密码长度不能少于6位' });
      return;
    }

    if (this.newPassword !== this.confirmPassword) {
      promptAction.showToast({ message: '两次输入的新密码不一致' });
      return;
    }

    if (this.oldPassword === this.newPassword) {
      promptAction.showToast({ message: '新密码不能与旧密码相同' });
      return;
    }

    this.isChangingPassword = true;

    try {
      // 调用修改密码接口
      const res = await updatePassword(this.user_token, this.newPassword, this.oldPassword);
      const result: CommonResponse = res.result as CommonResponse;

      if (result.code === 9000) {
        promptAction.showToast({ message: '密码修改成功，请重新登录' });
        // 清除token，返回登录页
        this.performLogoutActions();
      } else {
        promptAction.showToast({ message: result.msg ?? '密码修改失败' });
      }
    } catch (err) {
      console.error('🔥修改密码失败', err);
      promptAction.showToast({ message: '网络错误，修改失败' });
    } finally {
      this.isChangingPassword = false;
      this.showChangePassword = false;
      this.resetPasswordForm();
    }
  }

  // 注销账号逻辑
  private async doDestroyAccount() {
    if (this.destroyConfirm !== '确认注销') {
      promptAction.showToast({ message: '请输入"确认注销"以继续' });
      return;
    }

    this.isDestroyingAccount = true;

    promptAction.showDialog({
      title: '最后确认',
      message: '确定要永久注销账号吗？此操作不可逆！',
      buttons: [
        {
          text: '取消',
          color: '#999999'
        },
        {
          text: '确定注销',
          color: '#FF4E4E'
        }
      ]
    }).then(async (result) => {
      if (result.index === 1) {
        try {
          // 调用注销账号接口
          const res = await destroyAccount(this.user_token);
          const data: CommonResponse = res.result as CommonResponse;

          if (data.code === 9000) {
            promptAction.showToast({ message: '账号已注销' });
            // 清除所有本地数据并跳转到登录页
            this.performLogoutActions();
          } else {
            promptAction.showToast({ message: data.msg ?? '注销失败' });
          }
        } catch (err) {
          console.error('🔥注销账号失败', err);
          promptAction.showToast({ message: '网络错误，注销失败' });
        }
      }
      this.isDestroyingAccount = false;
      this.showDestroyAccount = false;
      this.destroyConfirm = '';
    });
  }

  // 退出登录逻辑
  private showLogoutDialog() {
    promptAction.showDialog({
      title: '退出登录',
      message: '确定要退出登录吗？',
      buttons: [
        {
          text: '取消',
          color: '#999999'
        },
        {
          text: '确定',
          color: $r('app.color.theme_color')
        }
      ]
    }).then(async (result) => {
      if (result.index === 1) {
        await this.performLogout();
      }
    });
  }

  // 执行退出登录操作
  private async performLogout(): Promise<void> {
    this.isLoggingOut = true;

    try {
      // 调用后端退出登录接口
      const res = await logout(this.user_token);
      const data: CommonResponse = res.result as CommonResponse;

      if (data.code === 9000) {
        promptAction.showToast({ message: '已退出登录' });
        // 执行退出后的清理和跳转
        this.performLogoutActions();
      } else {
        // 接口返回失败，但依然清除本地token（确保本地状态正确）
        console.warn('🔥退出登录接口返回异常:', data);
        promptAction.showToast({ message: data.msg ?? '退出登录失败，已清除本地登录状态' });
        this.performLogoutActions();
      }
    } catch (err) {
      console.error('🔥退出登录接口调用失败', err);
      // 即使网络错误，也清除本地token
      promptAction.showToast({ message: '网络错误，已清除本地登录状态' });
      this.performLogoutActions();
    } finally {
      this.isLoggingOut = false;
    }
  }

  // 执行退出登录后的清理和跳转操作
  private performLogoutActions(): void {
    // 1. 清除本地token
    removeStorage('user_token');

    // 2. 关闭安全中心页面
    this.onClose();

    // 3. 延迟一小段时间确保页面关闭，然后跳转到登录页
    setTimeout(() => {
      // 清除路由历史，跳转到登录页
      router.clear();
      router.replaceUrl({
        url: 'pages/LoginPage'
      });
    }, 100);
  }

  // 重置密码表单
  private resetPasswordForm() {
    this.oldPassword = '';
    this.newPassword = '';
    this.confirmPassword = '';
  }

  setOnClose(callback: () => void) {
    this.onClose = callback;
  }
}