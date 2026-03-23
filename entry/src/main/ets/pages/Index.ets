// 导入自定义组件
import Home from "../views/Home"
import MenuPage from "../views/Menu"
import ShopBag from "../views/ShopBag"
import My from "../views/My"

// 导入类型约束
import {tabBarDataItemType} from "../model/model"

@Entry
@Component
struct Index {
  // 当前选中的页签的索引
  @State currentIndex:number = 0;

  // tabBar所需要的数据
  private tabBarData: tabBarDataItemType[] = [{
    title: "首页", // 当前标签页的标题
    img: $r("app.media.home"),  // 未选中的图片
    img_active: $r("app.media.home_active") // 选中的图片
  },{
    title: "菜单", // 当前标签页的标题
    img: $r("app.media.menu"),  // 未选中的图片
    img_active: $r("app.media.menu_active") // 选中的图片
  },{
    title: "购物袋", // 当前标签页的标题
    img: $r("app.media.shopbag"),  // 未选中的图片
    img_active: $r("app.media.shopbag_active") // 选中的图片
  },{
    title: "我的", // 当前标签页的标题
    img: $r("app.media.my"),  // 未选中的图片
    img_active: $r("app.media.my_active") // 选中的图片
  }];


  // 页面内容
  build() {

    // 通过页签进行内容视图切换的容器组件
    Tabs({
      // 当前默认选中的页签
      index: $$this.currentIndex,
      barPosition: BarPosition.End
    }){
      // ForEach(数组, (数组项,下标)=>{ 绘制重复内容 })
      ForEach(this.tabBarData, (item:tabBarDataItemType, index:number)=>{

        TabContent(){
          // 标签页内容
          if(index == 0) Home()
          else if(index == 1) MenuPage()
          else if(index == 2) ShopBag()
          else My()
        }
        .tabBar(
          new BottomTabBarStyle(
            this.currentIndex == index ? item.img_active : item.img, // 第一个参数 icon
            item.title // 第二个参数 text
          )
          // 设置文本样式
            .labelStyle({
              selectedColor: $r("app.color.theme_color"), // 选中的颜色
              unselectedColor: $r("app.color.unselected_text_color") // 未选中的颜色
            })
        )

      })
    }
    // 添加监听tab切换
    .onChange( (idx)=>{
      console.log("当前选中的标签页的索引值 =>", idx)
      console.log("currentIndex的索引 =>", this.currentIndex)
      // 更新当前选中的索引
      this.currentIndex = idx;
    } )

  }
}