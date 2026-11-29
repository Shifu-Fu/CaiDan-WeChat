// 网络图加载失败兜底：替换成本地占位图，避免图床故障时出现白图
const PLACEHOLDER = '/assets/images/placeholder.jpg'

function onImgError(e) {
  const ds = e.currentTarget.dataset
  const list = ds.list
  const idx = ds.idx
  // 单图场景（非列表）：detail 页 hero 等，用 data-single 标记字段名
  if (ds.single) {
    const patch = {}
    patch[ds.single] = PLACEHOLDER
    this.setData(patch)
    return
  }
  if (!list || idx == null) return
  // 列表场景：支持 currentGroup.list 这类带点的路径
  const key = list + '[' + idx + '].image'
  const patch = {}
  patch[key] = PLACEHOLDER
  this.setData(patch)
}

module.exports = { onImgError, PLACEHOLDER }
