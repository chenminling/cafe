// 数据类型约束

// 表单验证数据的类型约束
export interface userMsg {
  phone: rule,
  password: rule,
  nickName?: rule
}
// 定义接口
export interface rule {
  val: string, // 当前属性的值
  regexpRule: RegExp, // 当前属性的匹配规则
  errMsg: string // 验证不通过的提示
}

// 首页tabBar所需要的类型约束
export interface tabBarDataItemType {
  title: string
  img: Resource
  img_active: Resource
}


// 首页数据约束 begin ***********************************
// 首页轮播图数据格式
export interface bannerResultType {
  code: number;
  result: bannerItemType[];
}

export interface bannerItemType {
  bannerImg: string;
  name: string;
  pid: string;
}


// 首页商品列表的数据格式
export interface productListType {
  code: number;
  result: productItem[];
}

export interface productItem {
  createdAt: string;
  desc: string;
  enname: string;
  id: number;
  isHot: number;
  largeImg: string;
  name: string;
  pid: string;
  price: string;
  smallImg: string;
  type: string;
  typeDesc: string;
  updatedAt: string;
}
// 首页数据约束 end ***********************************

// 菜单页数据约束 begin *********************************
export interface sideBarType {
  code: number;
  result: sideBarItem[];
}

export interface sideBarItem {
  createdAt: string;
  id: number;
  type: string;
  typeDesc: string;
  updatedAt: string;
}

// 搜索页数据类型 begin ****************************************
export interface searchProductType {
  code: string;
  msg: string;
  result: searchProductItem[];
}

export interface searchProductItem {
  createdAt: string;
  desc: string;
  enname: string;
  id: number;
  isHot: number;
  largeImg: string;
  name: string;
  pid: string;
  price: string;
  smallImg: string;
  type: string;
  typeDesc: string;
  updatedAt: string;
}

export interface AddressResponse {
  code: number;
  msg: string;
  result: AddressType[];
}
// *******************************************************
// 商品详情页
export interface productDetailResponse {
  code: number;
  msg: string;
  result: productDetailType[];
}

export interface productDetailType {
  cream: string;
  cream_desc: string;
  desc: string;
  enname: string;
  is_hot: number;
  large_img: string;
  milk: string;
  milk_desc: string;
  name: string;
  pid: string;
  price: string;
  small_img: string;
  sugar: string;
  sugar_desc: string;
  tem: string;
  tem_desc: string;
  type: string;
  type_desc: string;
}

// 商品规格的数据类型
export interface product_rule {
  tem?: product_rule_item,
  milk?: product_rule_item,
  sugar?: product_rule_item,
  cream?: product_rule_item
}

export interface product_rule_item {
  desc?: string  // 左边的描述
  arr?: string[]  // 右边的按钮
  idx?: number   // 默认选中
}

// *******************************************************
// 购物袋的数据约束
export interface shopBagResponse {
  code: number;
  msg: string;
  result: shopBagItem[];
}

export interface shopBagItem {
  count: number;
  created_at: string;
  desc: string;
  enname: string;
  is_hot: number;
  is_remove: number;
  large_img: string;
  name: string;
  pid: string;
  price: string;
  rule: string;
  sid: string;
  small_img: string;
  status: number;
  type: string;
  type_desc: string;
  updated_at: string;
  user_id: string;
}

// 在 model.ts 中添加以下类型定义

// 订单数据类型约束
export interface OrderItemType {
  id?: number;
  oid?: string;
  pid?: string;
  sid?: string;
  name?: string;
  enname?: string;
  price?: string;
  count?: number;
  rule?: string;
  small_img?: string;   // 你原来写的
  smallImg?: string;    // ✅ 后台返回的（新增）
  total_price?: string;
  created_at?: string;
  updated_at?: string;
}

export interface OrderType {
  id?: number;
  oid?: string;
  phone?: string;
  address?: string;
  receiver?: string;
  status?: number; // 0: 待支付, 1: 进行中, 2: 已完成, 3: 已取消
  total_price?: string;
  created_at?: string;
  updated_at?: string;
  items?: OrderItemType[];
}

export interface OrderResponse {
  code: number;
  msg: string;
  result: OrderType[];
}

// 提交订单商品类型
export interface CommitShopcartItem {
  sid: string;
  pid: string;
  name: string;
  enname: string;
  price: string;
  count: number;
  rule: string;
  small_img: string;
  total_price: string;
}

export interface CommitShopcartResponse {
  code: number;
  msg: string;
  result: CommitShopcartItem[];
}

// 地址数据类型约束
export interface AddressType {
  aid: string;
  name: string;
  tel: string;
  province: string;
  city: string;
  county: string;
  addressDetail: string;
  areaCode: string;
  postalCode: string;
  isDefault: string;
  createdAt?: string;
  updatedAt?: string;
}



export interface PayResult {
  oid: string;
}

export interface PayResponse {
  code: number;
  msg: string;
  result?: PayResult;   // 用接口代替字面量
}
export interface AddAddressResponse {
  code: number;
  msg: string;
}

export interface AddAddressParams {
  tokenString: string;
  name: string;
  tel: string;
  province: string;
  city: string;
  county: string;
  addressDetail: string;
  areaCode: string;
  postalCode: string;
  isDefault: string;
}

export interface DistrictParams {
  keywords: string;
  subdistrict: number;
  extensions: string;
  key: string;
}

// 原有的行政区划返回
export interface DistrictResponse {
  districts: DistrictItem[];
}

export interface DistrictItem {
  name: string;
  adcode: string;
}

// ============== 以下是新添加的接口 ==============

// API Hub 行政区划接口的数据列表结构
export interface DivisionListData {
  list: DivisionItem[];
  total?: number;
  page?: number;
  size?: number;
}

// API Hub 行政区划接口的完整响应结构
export interface DivisionApiResponse {
  code: number;
  msg: string;
  data: DivisionListData;
}

// API Hub 行政区划数据项
// export interface DivisionItem {
//   level: number;           // 层级：1=省，2=市，3=县
//   type: number;            // 类型代码
//   province_code: number;   // 省级代码
//   prefecture_code: number; // 市级代码
//   county_code: number;     // 县级代码
//   town_code: number;       // 乡镇代码
//   village_code: number;    // 村庄代码
//   division_code: number;   // 本级行政区划代码（核心字段）
//   division_name: string;   // 行政区划名称
//   division_alias: string;  // 行政区划别名
//   version: number;         // 数据版本年份
// }
// ✅ 替换你原来的 DivisionItem
export interface DivisionItem {
  level: number;
  division_code: number;
  division_name: string;
}
// ===== 追加 4 个参数接口 =====
export interface DeleteShopcartParams {
  tokenString: string;
  sids: string;
}
export interface DeleteAddressParams {
  tokenString: string;
  aid: string;
}
export interface EditAddressParams {
  tokenString: string;
  aid: string;
  name: string;
  tel: string;
  province: string;
  city: string;
  county: string;
  addressDetail: string;
  areaCode: string;
  postalCode: string;
  isDefault: string;
}
export interface FindAddressByAidParams {
  tokenString: string;
  aid: string;
}
// export interface FindAddressByAidParams {
//   tokenString: string;
//   aid: string;
// }
// export function addAddress(
//   token: string,
//   name: string,
//   tel: string,
//   province: string,
//   city: string,
//   county: string,
//   addressDetail: string,
//   areaCode: string,
//   postalCode: string,
//   isDefault: string
// ): Promise<http.HttpResponse> {
//   return request("/addAddress", "post", Object({
//     tokenString: token,
//     name,
//     tel,
//     province,
//     city,
//     county,
//     addressDetail,
//     areaCode,
//     postalCode,
//     isDefault
//   }))
// }
//

// 个人资料数据类型
export interface UserProfileType {
  nickName?: string;      // 昵称
  desc?: string;          // 简介
  avatar?: string;        // 头像
  phone?: string;         // 手机号
  createdAt?: string;     // 创建时间
}

export interface UserProfileResponse {
  code: number;
  msg: string;
  result: UserProfileType;
}

// 修改个人资料响应
export interface UpdateProfileResponse {
  code: number;
  msg: string;
}

/** 订单扁平项（后端返回的单条格式） */
export interface OrderFlatItem {
  id: number;
  oid: string;
  pid: string;
  name: string;
  enname: string;
  price: string;
  count: number;
  rule: string;
  smallImg: string;
  status: number;
  createdAt: string;
  receiver: string;
  phone: string;
  address: string;
}


// model/model.ts
// 个人资料数据模型
/* ====== 个人资料 ====== */
export interface AccountInfo {
  id: number;
  phone: string;
  nickname: string;
  desc: string;
  avatar: string;
  userBg?: string;
}

export interface AccountInfoResponse {
  code: number;
  msg: string;
  result: AccountInfo;
}

// 我的页面数据模型
export interface MyInfo {
  userId?: string;
  nickname?: string;
  avatar?: string;
  signature?: string;
}

export interface MyInfoResponse {
  code: number;
  message: string;
  data: MyInfo;
}
/* ===== 通用接口返回格式 ===== */
export interface ApiResult<T> {
  code: number;
  msg:  string;
  result: T;
}
// model.ts
export interface LikeListResponse {
  code: number;          // 2000
  msg:  string;
  result: productItem[]; // 7 条
}
export interface ToggleLikeResponse {
  code: number;
  msg:  string;
}
export interface TokenParams { tokenString: string }

// model/model.ts - 添加以下类型

// 修改密码参数
export interface UpdatePasswordParams {
  tokenString: string;
  password: string;
  oldPassword: string;
}

// 修改昵称参数
export interface UpdateNickNameParams {
  tokenString: string;
  nickName: string;
}

// 修改简介参数
export interface UpdateDescParams {
  tokenString: string;
  desc: string;
}

// 退出登录参数
export interface LogoutParams {
  tokenString: string;
}

// 注销账号参数
export interface DestroyAccountParams {
  tokenString: string;
}

// 通用响应接口
export interface CommonResponse {
  code: number;
  msg: string;
}

// 修改头像参数
export interface UpdateAvatarParams {
  tokenString: string;
  imgType: string;
  serverBase64Img: string;
}

// 修改背景参数
export interface UpdateUserBgParams {
  tokenString: string;
  imgType: string;
  serverBase64Img: string;
}
