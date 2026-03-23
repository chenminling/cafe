// 网络请求接口
import { http } from "@kit.NetworkKit";
import { request } from "./request";
// api/api.ts - 修改以下部分

// 在文件顶部添加导入
import {
  AddAddressParams,
  DistrictParams,
  DeleteShopcartParams,
  DeleteAddressParams,
  EditAddressParams,
  TokenParams,
  // 添加以下导入
  UpdateNickNameParams,
  UpdateDescParams,
  UpdatePasswordParams,
  LogoutParams,
  DestroyAccountParams,
  UpdateAvatarParams,
  UpdateUserBgParams
} from '../model/model';

/**
 * @description 注册接口, https://kf.webxyq.com/register, POST
 * @param phone 手机号
 * @param password 密码
 * @param nickName 昵称
 * @returns
 */
export function register(phone: string, password: string, nickName: string): Promise<http.HttpResponse> {
  // 发起网络请求
  return request("/register", "post", Object({
    nickName,
    password,
    phone
  }))
}

/**
 * @description 登陆接口, https://kf.webxyq.com/login, POST
 * @param phone
 * @param password
 * @returns
 */
export function login(phone: string, password: string): Promise<http.HttpResponse> {
  // 发起网络请求
  return request("/login", "post", Object({
    password,
    phone
  }))
}

/**
 * @description banner接口, https://kf.webxyq.com/banner, GET
 * @returns
 */
export function banner(): Promise<http.HttpResponse> {
  // 发起网络请求
  return request("/banner", "get", Object({}))
}


// 首页商品数据
// 请求地址：/typeProducts
// 请求类型： GET
// 请求参数： {
//   key: 'isHot',
//   value: 1
// }
export function homeProductList(): Promise<http.HttpResponse> {
  // 发起网络请求
  return request("/typeProducts", "get", Object({
    key: "isHot",
    value: "1"
  }))
}

// 商品类型接口
// 请求地址：http://apis.netstart.cn/coffee/type
// 请求类型： GET
// 请求参数： {
//   appkey: 你的appkey
// }
export function menuSideBar(): Promise<http.HttpResponse> {
  // 发起网络请求
  return request("/type", "get", Object({}))
}


// 根据商品类型获取商品接口
// 请求地址：http://apis.netstart.cn/coffee/typeProducts
// 请求类型： GET
// 请求参数： {
//   appkey: 你的appkey,
//   key: '商品类型键名',
//   value: '商品类型值'
// }
export function menuProductList(val: string): Promise<http.HttpResponse> {
  // 发起网络请求
  return request("/typeProducts", "get", Object({
    key: 'type',
    value: val
  }))
}

/**
 * @description 搜索商品接口
 * @param val 搜索关键字
 * @returns
 */
export function searchProduct(val: string): Promise<http.HttpResponse> {
  // 发起网络请求
  return request("/search", "get", Object({
    name: val
  }))
}

/**
 * @description 商品详情
 * @param pid 商品id
 * @returns
 */
export function productDetail(pid: string): Promise<http.HttpResponse> {
  // 发起网络请求
  return request("/productDetail", "get", Object({
    pid: pid
  }))
}


/**
 * @description 收藏/取消 收藏商品的接口
 * @param current_state 当前商品的状态 true表示当前已收藏 false表示当前未收藏
 * @param pid 商品id
 * @param token 用户token
 * @returns
 */
export function toggleLike(current_state: boolean, pid: string, token: string): Promise<http.HttpResponse> {
  // 当前是收藏状态则取消收藏, 当前未收藏状态则收藏
  let url = current_state ? "/notlike" : "/like";

  return request(url, "post", Object({
    pid: pid,
    tokenString: token
  }))
}


/**
 * @description 查询商品是否被收藏
 * @param pid 商品id
 * @param token 用户token
 * @returns
 */
export function findLike(pid: string, token: string): Promise<http.HttpResponse> {
  return request("/findlike", "get", Object({
    pid: pid,
    tokenString: token
  }))
}

// 个人页面 -- 我的收藏
/**
 * @description 查询用户收藏的所有商品
 * @param token 用户token
 * @returns
 */

export function findAllLike(token: string): Promise<http.HttpResponse> {
  const params: TokenParams = { tokenString: token }; // ✅ 显式类型
  return request('/findAllLike', 'get', params);
}

/**
 * @description 添加购物车的方法
 * @param pid 商品id
 * @param count 商品数量
 * @param rule 商品规格，如：无糖/默认奶油
 * @param token 用户token
 * @returns
 */
export function addShopcart(pid: string, count: string, rule: string, token: string): Promise<http.HttpResponse> {
  return request("/addShopcart", "post", Object({
    pid,
    count,
    rule,
    tokenString: token
  }))
}

// 获取购物车商品条目
// 请求地址：http://apis.netstart.cn/coffee/shopcartRows
// 请求类型： GET
// 请求参数： {
//   tokenString: token字符串
// }
export function shopcartRows(token: string): Promise<http.HttpResponse> {
  return request("/shopcartRows", "get", Object({
    tokenString: token
  }))
}

// 查询用户所有购物车条数接口
// 请求地址：http://apis.netstart.cn/coffee/findAllShopcart
// 请求类型： GET
// 请求参数： {
//   tokenString: token字符串
// }
export function findAllShopcart(token: string): Promise<http.HttpResponse> {
  return request("/findAllShopcart", "get", Object({
    tokenString: token
  }))
}


/**
 * @description 修改购物车商品数量接口
 * @param token 用户token
 * @param sid 购物车商品id
 * @param count 当前商品要修改的数量
 * @returns
 */
export function modifyShopcartCount(token: string, sid: string, count: string): Promise<http.HttpResponse> {
  return request("/modifyShopcartCount", "post", Object({
    tokenString: token,
    sid,
    count
  }))
}


// 删除 一个或者多个 购物车商品接口 该接口为：逻辑删除(假删除，数据仍在数据库中，但不能查询，以便后续客服手动恢复)
// 请求地址：http://apis.netstart.cn/coffee/removeShopcart
// 请求类型： POST
// 请求参数： {
//   tokenString: token字符串,
//   sids: sid购物车唯一标识集合字符串
// }
//
// 其中 sids 值为 序列化后的数组字符串： JSON.stringify([sid1, sid2, sid3])
export function removeShopcart(token: string, sids: string): Promise<http.HttpResponse> {
  return request("/removeShopcart", "post", Object({
    tokenString: token,
    sids,
  }))
}

// 在 api.ts 中添加以下接口

/**
 * @description 提交订单页面查询需要购买商品接口
 * @param token 用户token
 * @param sids 购物车唯一标识集合
 * @returns
 */
export function commitShopcart(token: string, sids: string): Promise<http.HttpResponse> {
  return request("/commitShopcart", "get", Object({
    tokenString: token,
    sids: sids
  }))
}

/**
 * @description 立即结算接口
 * @param token 用户token
 * @param sids 购物车唯一标识集合
 * @param phone 手机号
 * @param address 收货地址
 * @param receiver 收货人
 * @returns
 */
export function pay(token: string, sids: string, phone: string, address: string,
  receiver: string): Promise<http.HttpResponse> {
  return request("/pay", "post", Object({
    tokenString: token,
    sids: sids,
    phone: phone,
    address: address,
    receiver: receiver
  }))
}

/**
 * @description 查询订单接口
 * @param token 用户token
 * @param status 订单状态：0-全部，1-进行中，2-已完成
 * @returns
 */
export function findOrder(token: string, status: string): Promise<http.HttpResponse> {
  return request("/findOrder", "get", Object({
    tokenString: token,
    status: status
  }))
}

/**
 * @description 确认收货接口
 * @param token 用户token
 * @param oid 订单oid
 * @returns
 */
export function receive(token: string, oid: string): Promise<http.HttpResponse> {
  return request("/receive", "post", Object({
    tokenString: token,
    oid: oid
  }))
}

export function findAddress(token: string): Promise<http.HttpResponse> {
  console.info('🔥findAddress 被调用，token=', token);
  return request("/findAddress", "get", Object({
    tokenString: token
  }))
}

/**
 * @description 删除订单接口
 * @param token 用户token
 * @param oid 订单oid
 * @returns
 */
export function removeOrder(token: string, oid: string): Promise<http.HttpResponse> {
  return request("/removeOrder", "post", Object({
    tokenString: token,
    oid: oid
  }))
}

/**
 * @description 获取购物车商品总数量
 * @param token 用户token
 * @returns
 */
export function shopcartCount(token: string): Promise<http.HttpResponse> {
  return request("/shopcartCount", "get", Object({
    tokenString: token
  }))
}

/**
 * @description 根据地址aid查询地址接口
 * @param token 用户token
 * @param aid 地址唯一标识
 * @returns
 */
export function findAddressByAid(token: string, aid: string): Promise<http.HttpResponse> {
  return request("/findAddressByAid", "get", Object({
    tokenString: token,
    aid: aid
  }))
}

export function addAddress(
  token: string,
  name: string,
  tel: string,
  province: string,
  city: string,
  county: string,
  addressDetail: string,
  areaCode: string,
  postalCode: string,
  isDefault: string
): Promise<http.HttpResponse> {
  const params: AddAddressParams = {
    tokenString: token,
    name,
    tel,
    province,
    city,
    county,
    addressDetail,
    areaCode,
    postalCode,
    isDefault
  };
  return request('/addAddress', 'post', params);
}

/** 获取高德行政区划（省=100000，市=adcode，区=adcode） */

export function getDistrict(adcode: string, level: 1 | 2 | 3): Promise<http.HttpResponse> {
  const params: DistrictParams = {
    keywords: adcode,
    subdistrict: level,
    extensions: 'base',
    key: 'd4d8a3d3d2d2d2d2d2d2d2d2d2d2d2d2d2d2d2d2d2d2d2d2d2d2d2d2d2d2d2d2d2d2d2d2d2d2d2d2d2d2d2d2d'
  };
  return request('/v3/config/district', 'get', params);
}

/** 获取高德行政区划（省=100000，市/区=adcode） */
export function getArea(adcode: string, level: 1 | 2 | 3): Promise<http.HttpResponse> {
  const url =
    `https://restapi.amap.com/v3/config/district?keywords=${adcode}&subdistrict=${level}&extensions=base&key=d4d8a3d3d2d2d2d2d2d2d2d2d2d2d2d2d2d2`;
  const httpReq = http.createHttp();
  return httpReq.request(url, {
    method: http.RequestMethod.GET,
    expectDataType: http.HttpDataType.OBJECT
  });
}

// ===== 以下 4 个为缺失接口，追加即可 =====

// ===== 追加 3 个缺失接口 =====
// 物理删除购物车（真删除）
export function deleteShopcart(token: string, sids: string): Promise<http.HttpResponse> {
  const params: DeleteShopcartParams = { tokenString: token, sids: sids };
  return request('/deleteShopcart', 'post', params);
}

// 删除地址
export function deleteAddress(token: string, aid: string): Promise<http.HttpResponse> {
  const params: DeleteAddressParams = { tokenString: token, aid: aid };
  return request('/deleteAddress', 'post', params);
}

// 编辑地址
export function editAddress(
  token: string,
  aid: string,
  name: string,
  tel: string,
  province: string,
  city: string,
  county: string,
  addressDetail: string,
  areaCode: string,
  postalCode: string,
  isDefault: string
): Promise<http.HttpResponse> {
  const params: EditAddressParams = {
    tokenString: token,
    aid,
    name,
    tel,
    province,
    city,
    county,
    addressDetail,
    areaCode,
    postalCode,
    isDefault
  };
  return request('/editAddress', 'post', params);
}

// 在 api/api.ts 中添加以下接口




/**
 * @description 我的接口（查询个人信息）
 * @param token 用户token
 * @returns
 */
export function findMy(token: string): Promise<http.HttpResponse> {
  return request("/findMy", "get", Object({
    tokenString: token
  }))
}

/**
 * @description 个人资料接口
 * @param token 用户token
 * @returns
 */
export function findAccountInfo(token: string): Promise<http.HttpResponse> {
  return request("/findAccountInfo", "get", Object({
    tokenString: token
  }))
}

/**
 * @description 修改昵称接口
 * @param token 用户token
 * @param nickName 新昵称
 * @returns
 */
export function updateNickName(token: string, nickName: string): Promise<http.HttpResponse> {
  return request("/updateNickName", "post", Object({
    tokenString: token,
    nickName: nickName
  }))
}


// api/api.ts 末尾追加：单独设置默认地址接口（可选，也可复用editAddress）
/**
 * @description 设置默认地址接口
 * @param token 用户token
 * @param aid 地址唯一标识
 * @returns
 */
export function setDefaultAddress(token: string, aid: string): Promise<http.HttpResponse> {
  return request("/setDefaultAddress", "post", Object({
    tokenString: token,
    aid: aid
  }))
}

// api/api.ts - 添加以下接口

/**
 * @description 修改昵称接口
 * @param token 用户token
 * @param nickName 新昵称
 * @returns
 */

/**
 * @description 修改简介接口
 * @param token 用户token
 * @param desc 新简介
 * @returns
 */
export function updateDesc(token: string, desc: string): Promise<http.HttpResponse> {
  const params: UpdateDescParams = {
    tokenString: token,
    desc: desc
  };
  return request("/updateDesc", "post", params);
}

/**
 * @description 修改密码接口
 * @param token 用户token
 * @param password 新密码
 * @param oldPassword 旧密码
 * @returns
 */
export function updatePassword(token: string, password: string, oldPassword: string): Promise<http.HttpResponse> {
  const params: UpdatePasswordParams = {
    tokenString: token,
    password: password,
    oldPassword: oldPassword
  };
  return request("/updatePassword", "post", params);
}

/**
 * @description 退出登录接口
 * @param token 用户token
 * @returns
 */
export function logout(token: string): Promise<http.HttpResponse> {
  const params: LogoutParams = {
    tokenString: token
  };
  return request("/logout", "post", params);
}

/**
 * @description 注销账号接口
 * @param token 用户token
 * @returns
 */
export function destroyAccount(token: string): Promise<http.HttpResponse> {
  const params: DestroyAccountParams = {
    tokenString: token
  };
  return request("/destroyAccount", "post", params);
}

/**
 * @description 上传头像接口
 * @param token 用户token
 * @param imgType 图片类型
 * @param serverBase64Img 图片base64码
 * @returns
 */
export function updateAvatar(token: string, imgType: string, serverBase64Img: string): Promise<http.HttpResponse> {
  const params: UpdateAvatarParams = {
    tokenString: token,
    imgType: imgType,
    serverBase64Img: serverBase64Img
  };
  return request("/updateAvatar", "post", params);
}

/**
 * @description 上传用户背景接口
 * @param token 用户token
 * @param imgType 图片类型
 * @param serverBase64Img 图片base64码
 * @returns
 */
export function updateUserBg(token: string, imgType: string, serverBase64Img: string): Promise<http.HttpResponse> {
  const params: UpdateUserBgParams = {
    tokenString: token,
    imgType: imgType,
    serverBase64Img: serverBase64Img
  };
  return request("/updateUserBg", "post", params);
}