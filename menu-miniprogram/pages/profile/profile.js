const cloudUtil = require('../../utils/cloud.js')
const profileSvc = require('../../utils/profile.js')
const app = getApp()

const STATUS_TEXT = { pending: '待处理', confirmed: '已确认', paid: '已接单', cooking: '制作中', done: '已完成', cancelled: '已取消' }
const STATUS_HINT = { paid: '大厨已接单，即将开始制作', cooking: '大厨正在制作中，请稍候', done: '已完成，祝您用餐愉快', cancelled: '订单已取消' }

Page({
  data: {
    signedIn: false,
    loginState: 'pending',
    orders: [],
    loading: true,
    nickName: '',
    avatarUrl: '',
    avatarData: '',
    showUgcTools: false,   // 业主工具（上传菜品/留言）默认隐藏，管理码验证后显示
  },

  onShow() {
    this.setData({
      signedIn: app.globalData.signedIn,
      loginState: app.globalData.loginState || 'pending',
      showUgcTools: !!app.globalData.showUgcTools,
    })
    // 先显示本地缓存，再从云端刷新
    const cached = profileSvc.getCached()
    this.setData({ nickName: cached.nickName || '', avatarUrl: cached.avatarUrl || '', avatarData: cached.avatarData || '' })
    this.refreshProfile()
    this.loadOrders()
  },

  async refreshProfile() {
    if (!app.globalData.signedIn || !cloudUtil.isReady()) return
    try {
      const p = await profileSvc.loadFromCloud(cloudUtil.getCloud())
      if (p) this.setData({ nickName: p.nickName, avatarUrl: p.avatarUrl, avatarData: p.avatarData })
    } catch (e) {}
  },

  // 选择微信头像（open-type=chooseAvatar 回调）
  async onChooseAvatar(e) {
    const tempPath = e.detail.avatarUrl
    if (!tempPath) return
    this.setData({ avatarUrl: tempPath })
    if (!app.globalData.signedIn || !cloudUtil.isReady()) {
      wx.showToast({ title: '正在登录，头像稍后自动保存', icon: 'none' })
      return
    }
    wx.showLoading({ title: '保存头像…', mask: true })
    try {
      const cloud = cloudUtil.getCloud()
      const dataUrl = await profileSvc.imageToDataUrl(tempPath, 200, 60)
      await profileSvc.saveToCloud(cloud, this.data.nickName || '', dataUrl)
      profileSvc.cache({ nickName: this.data.nickName || '', avatarData: dataUrl, avatarUrl: dataUrl })
      this.setData({ avatarData: dataUrl, avatarUrl: dataUrl })
      wx.hideLoading()
      wx.showToast({ title: '头像已保存', icon: 'success' })
    } catch (err) {
      wx.hideLoading()
      wx.showToast({ title: '头像保存失败', icon: 'none' })
    }
  },

  onNicknameInput(e) {
    this.setData({ nickName: e.detail.value })
  },

  async onNicknameBlur() {
    const name = (this.data.nickName || '').trim()
    if (!name) return
    if (!app.globalData.signedIn || !cloudUtil.isReady()) return
    try {
      const cloud = cloudUtil.getCloud()
      await profileSvc.saveToCloud(cloud, name, this.data.avatarData || '')
      profileSvc.cache({ nickName: name, avatarData: this.data.avatarData || '', avatarUrl: this.data.avatarUrl || '' })
    } catch (e) {}
  },

  async onUserTap() {
    if (app.globalData.loginState !== 'failed') return
    wx.showLoading({ title: '重试登录…', mask: true })
    await app.retryLogin()
    wx.hideLoading()
    this.setData({
      signedIn: app.globalData.signedIn,
      loginState: app.globalData.loginState,
    })
    if (app.globalData.signedIn) {
      wx.showToast({ title: '登录成功', icon: 'success' })
      this.loadOrders()
    } else {
      wx.showToast({ title: app.globalData.loginError || '仍失败', icon: 'none' })
    }
  },

  async loadOrders() {
    if (!app.globalData.signedIn) {
      this.setData({ loading: false, orders: [] })
      return
    }
    this.setData({ loading: true })
    try {
      const cloud = cloudUtil.getCloud()
      const { data, error } = await cloud.database
        .from('orders')
        .select('*')
        .order('created_at', { ascending: false })
        .limit(30)
      if (error) throw new Error(error.message)
      const orders = (data || []).map((o) => {
        let summary = ''
        try {
          const items = typeof o.items === 'string' ? JSON.parse(o.items) : o.items
          summary = items.map((x) => x.name + '×' + x.qty).join('、')
        } catch (e) { summary = '订单详情' }
        const d = new Date(o.created_at)
        return Object.assign({}, o, {
          statusText: STATUS_TEXT[o.status] || o.status,
          statusHint: STATUS_HINT[o.status] || '',
          summary,
          timeText: isNaN(d.getTime()) ? '' : (d.getMonth() + 1) + '月' + d.getDate() + '日 ' + String(d.getHours()).padStart(2, '0') + ':' + String(d.getMinutes()).padStart(2, '0'),
          total: Number(o.total).toFixed(0),
        })
      })
      this.setData({ orders, loading: false })
    } catch (e) {
      this.setData({ orders: [], loading: false })
    }
  },

  // 长按"我的订单"标题输入管理码，解锁业主工具
  unlockOwnerTools() {
    wx.showModal({
      title: '业主功能',
      content: '请输入管理码以开启菜品管理功能',
      editable: true,
      placeholderText: '管理码',
      success: async (res) => {
        if (!res.confirm || !res.content || !res.content.trim()) return
        if (!cloudUtil.isReady()) {
          wx.showToast({ title: '云服务未就绪，请稍后再试', icon: 'none' })
          return
        }
        try {
          const cloud = cloudUtil.getCloud()
          const { error } = await cloud.database.rpc('admin_list_orders', { input_code: res.content.trim() })
          if (error) throw new Error(error.message)
          app.globalData.showUgcTools = true
          this.setData({ showUgcTools: true })
          wx.showToast({ title: '已开启业主功能', icon: 'success' })
        } catch (e) {
          wx.showToast({ title: '管理码错误', icon: 'none' })
        }
      },
    })
  },

  goRecognize() {
    if (!this.data.showUgcTools) return wx.showToast({ title: '请先长按"我的订单"验证管理码', icon: 'none' })
    wx.navigateTo({ url: '/sub/recognize/recognize' })
  },
  goIngredients() {
    wx.switchTab({ url: '/pages/ingredients/ingredients' })
  },
  goAdmin() {
    wx.navigateTo({ url: '/sub/admin/admin' })
  },
  goMessages() {
    if (!this.data.showUgcTools) return wx.showToast({ title: '请先长按"我的订单"验证管理码', icon: 'none' })
    wx.navigateTo({ url: '/sub/messages/messages' })
  },
  goFavorites() {
    wx.navigateTo({ url: '/sub/favorites/favorites' })
  },
})
