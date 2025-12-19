Page({
  data:{ statusBarHeight:20 },
  onLoad(){
    const app=getApp(); this.setData({ statusBarHeight: app.globalData.statusBarHeight||20 })
    this.auto = setTimeout(()=>{ this.enter() }, 3000)
  },
  enter(){
    if(this.auto){ clearTimeout(this.auto); this.auto=null }
    wx.switchTab({url:'/pages/home/home'})
  },
  onUnload(){ if(this.auto){ clearTimeout(this.auto); this.auto=null } }
})