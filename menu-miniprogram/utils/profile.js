// 用户资料：昵称 + 头像。图片以 base64 data URL 存数据库（小程序SDK不支持二进制body上传）
const CACHE_KEY = 'user_profile_cache_v1'

function getCached() {
  try {
    return wx.getStorageSync(CACHE_KEY) || { nickName: '', avatarUrl: '', avatarData: '' }
  } catch (e) {
    return { nickName: '', avatarUrl: '', avatarData: '' }
  }
}

function cache(profile) {
  try { wx.setStorageSync(CACHE_KEY, profile) } catch (e) {}
}

// 通用：压缩本地图片为 base64 data URL（小程序SDK只能传字符串，故图片存数据库）
// maxW：目标宽度(px)，真正生效（旧版只传quality、忽略宽度，导致手机高清图过大）
// quality：初始质量；maxKB：base64体积上限，超了自动降质量重压
const MAX_BASE64_KB = 120

function readBase64(filePath) {
  return new Promise((resolve, reject) => {
    wx.getFileSystemManager().readFile({
      filePath,
      encoding: 'base64',
      success: (r) => resolve(r.data || ''),
      fail: reject,
    })
  })
}

function compressOnce(src, quality, maxW) {
  return new Promise((resolve, reject) => {
    const opt = { src, quality, success: (res) => resolve(res.tempFilePath), fail: reject }
    // compressedWidth 需基础库 >= 2.26.0；低版本传了也会被忽略，不报错
    if (maxW) opt.compressedWidth = maxW
    wx.compressImage(opt)
  })
}

async function imageToDataUrl(tempFilePath, maxW, quality, maxKB) {
  maxW = maxW || 600
  quality = quality || 60
  const limitKB = maxKB || MAX_BASE64_KB
  let q = quality
  try {
    // 第一压：按目标宽度 + 初始质量
    let out = await compressOnce(tempFilePath, q, maxW)
    let b64 = await readBase64(out)
    // 超限则逐级降质量重压（对压缩后的图再压，尺寸已固定不再缩）
    let tries = 0
    while (b64.length / 1024 > limitKB && q > 30 && tries < 4) {
      q = Math.max(30, q - 15)
      out = await compressOnce(out, q, 0)
      b64 = await readBase64(out)
      tries++
    }
    return 'data:image/jpeg;base64,' + b64
  } catch (e) {
    // 压缩失败则回退：直接读原图（保证功能不中断）
    try {
      const b64 = await readBase64(tempFilePath)
      return 'data:image/jpeg;base64,' + b64
    } catch (e2) {
      throw e2
    }
  }
}

// 从云端读取我的资料（头像直接是 data URL）
async function loadFromCloud(cloud) {
  try {
    const { data, error } = await cloud.database
      .from('user_profiles')
      .select('nick_name, avatar_data')
      .limit(1)
    if (error || !data || data.length === 0) return null
    const row = data[0]
    const profile = {
      nickName: row.nick_name || '',
      avatarData: row.avatar_data || '',
      avatarUrl: row.avatar_data || '',
    }
    cache(profile)
    return profile
  } catch (e) {
    return null
  }
}

// 保存资料到云端（含头像 data）
async function saveToCloud(cloud, nickName, avatarData) {
  const { data: existing, error: e1 } = await cloud.database
    .from('user_profiles')
    .select('id')
    .limit(1)

  if (e1) throw new Error(e1.message)
  const payload = { nick_name: nickName, avatar_data: avatarData || '', updated_at: new Date().toISOString() }

  if (existing && existing.length > 0) {
    const { error } = await cloud.database
      .from('user_profiles')
      .update(payload)
      .eq('id', existing[0].id)
    if (error) throw new Error(error.message)
  } else {
    const { error } = await cloud.database
      .from('user_profiles')
      .insert(payload)
    if (error) throw new Error(error.message)
  }
}

module.exports = { getCached, cache, imageToDataUrl, loadFromCloud, saveToCloud }
