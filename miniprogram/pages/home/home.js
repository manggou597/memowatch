Page({
  data:{ statusBarHeight:20 },
  onLoad(){ const app=getApp(); this.setData({ statusBarHeight: app.globalData.statusBarHeight||20 }) },
  go(e){ const url=e.currentTarget.dataset.target; wx.navigateTo({url}) }
})