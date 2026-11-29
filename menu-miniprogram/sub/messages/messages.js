const cloudUtil = require('../../utils/cloud.js')
const profileSvc = require('../../utils/profile.js')

Page({
  data: {
    messages: [],
    author: '',
    text: '',
    sending: false,
  },

  onLoad() {
    const cached = profileSvc.getCached()
    this.setData({ author: cached.nickName || '' })
    this.loadMessages()
  },

  onPullDownRefresh() {
    this.loadMessages().then(() => wx.stopPullDownRefresh())
  },

  async loadMessages() {
    if (!cloudUtil.isReady()) return
    try {
      const cloud = cloudUtil.getCloud()
      const { data, error } = await cloud.database.rpc('public_list_messages')
      if (error) return
      const messages = (data || []).map((m) => ({
        id: m.id,
        author: m.author || '匿名食客',
        authorAvatar: (m.author || '匿')[0],
        content: m.content,
        timeText: this.formatTime(m.created_at),
      }))
      this.setData({ messages })
    } catch (e) {}
  },

  onAuthorInput(e) { this.setData({ author: e.detail.value }) },
  onTextInput(e) { this.setData({ text: e.detail.value }) },

  async submit() {
    const content = (this.data.text || '').trim()
    if (!content) {
      wx.showToast({ title: '先写点内容', icon: 'none' })
      return
    }
    if (!cloudUtil.isReady()) {
      wx.showToast({ title: '云服务未就绪，请重新发布', icon: 'none' })
      return
    }
    this.setData({ sending: true })
    wx.showLoading({ title: '发送中…', mask: true })
    try {
      const cloud = cloudUtil.getCloud()
      const author = (this.data.author || '').trim() || '匿名食客'
      await cloud.database.rpc('public_add_message', { p_author: author, p_content: content })
      wx.hideLoading()
      this.setData({ text: '' })
      profileSvc.cache(Object.assign(profileSvc.getCached(), { nickName: author }))
      this.loadMessages()
      wx.showToast({ title: '留言成功', icon: 'success' })
    } catch (e) {
      wx.hideLoading()
      wx.showToast({ title: '留言失败', icon: 'none' })
    } finally {
      this.setData({ sending: false })
    }
  },

  deleteMsg(e) {
    const id = e.currentTarget.dataset.id
    wx.showModal({
      title: '删除留言',
      content: '确定删除这条留言吗？',
      success: async (res) => {
        if (!res.confirm) return
        if (!cloudUtil.isReady()) return
        try {
          const cloud = cloudUtil.getCloud()
          await cloud.database.rpc('public_delete_message', { p_id: id })
          this.loadMessages()
          wx.showToast({ title: '已删除', icon: 'success' })
        } catch (err) {
          wx.showToast({ title: '删除失败', icon: 'none' })
        }
      },
    })
  },

  formatTime(ts) {
    const d = new Date(ts)
    if (isNaN(d.getTime())) return ''
    return (d.getMonth() + 1) + '/' + d.getDate() + ' ' + String(d.getHours()).padStart(2, '0') + ':' + String(d.getMinutes()).padStart(2, '0')
  },
})
