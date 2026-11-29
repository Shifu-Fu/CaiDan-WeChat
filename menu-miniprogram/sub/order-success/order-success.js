Page({
  data: { orderId: '', tableNo: '', dishCount: 0, total: '0' },

  onLoad(options) {
    this.setData({
      orderId: options.id || '',
      tableNo: decodeURIComponent(options.table || ''),
      dishCount: Number(options.count) || 0,
      total: options.total || '0',
    })
  },

  goOrders() { wx.switchTab({ url: '/pages/profile/profile' }) },
  goMenu() { wx.switchTab({ url: '/pages/menu/menu' }) },
})
