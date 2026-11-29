const cloudUtil = require('../../utils/cloud.js')
const app = getApp()

Page({
  data: { list: [] },

  onShow() { this.loadFavs() },

  onPullDownRefresh() {
    this.loadFavs().then(() => wx.stopPullDownRefresh())
  },

  async loadFavs() {
    if (!cloudUtil.isReady()) return
    try {
      const cloud = cloudUtil.getCloud()
      const { data, error } = await cloud.database.from('favorites')
        .select('*').order('created_at', { ascending: false }).limit(200)
      if (error) return
      // dish_id 形如 L12 / C34，映射回数字 id 供跳转
      const cache = app.globalData.allDishes || []
      const list = (data || []).map((f) => {
        const key = f.dish_id || ''
        const dish = cache.find((d) => (d.source === 'cloud' ? 'C' + d.cloudId : 'L' + d.id) === key)
        return {
          id: f.id,
          dishId: dish ? dish.id : null,
          dishName: f.dish_name || '已下架的菜',
        }
      })
      this.setData({ list })
    } catch (e) {}
  },

  goDetail(e) {
    const id = e.currentTarget.dataset.id
    if (id) wx.navigateTo({ url: '/sub/detail/detail?id=' + id })
    else wx.showToast({ title: '菜品已下架', icon: 'none' })
  },

  removeFav(e) {
    const id = e.currentTarget.dataset.id
    wx.showModal({
      title: '取消收藏',
      content: '确定取消收藏这道菜吗？',
      success: async (res) => {
        if (!res.confirm) return
        if (!cloudUtil.isReady()) return
        try {
          const cloud = cloudUtil.getCloud()
          await cloud.database.from('favorites').delete().eq('id', id)
          this.loadFavs()
          wx.showToast({ title: '已取消', icon: 'success' })
        } catch (err) {
          wx.showToast({ title: '失败', icon: 'none' })
        }
      },
    })
  },
})
