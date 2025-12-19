const api = require('../../services/api.js')
const config = require('../../utils/config.js')
const http = require('../../services/http.js')
Page({
  data:{
    connected:false,
    heartRate:0,
    stress:0,
    bloodOxygen:0,
    location:'未获取',
    lastSyncTime:'从未同步',
    statusBarHeight:20,
    contentTop:0
  },
  onLoad(){
    // 如果没有配置服务器，允许使用模拟数据
    if(!http.hasBase()){
      console.log('ℹ️ 未配置服务器地址，使用本地模拟数据')
    } else {
      // 有服务器地址时，检查配置
      if(!config.checkConfig()){
        return
      }
    }
    const app=getApp();
    const info = wx.getSystemInfoSync()
    const status = app.globalData.statusBarHeight||20
    const third = Math.floor((info.windowHeight||600) * 0.33)
    this.setData({ statusBarHeight: status, contentTop: third })
  },
  onUnload(){ if(this.timer){clearInterval(this.timer);this.timer=null} },
  goBack(){ wx.navigateBack({ delta:1 }) },
  toggle(){
    // 如果没有配置服务器，允许使用模拟数据
    if(!http.hasBase()){
      console.log('ℹ️ 使用本地模拟数据')
    } else {
      // 有服务器地址时，检查配置
      if(!config.checkConfig()){
        return
      }
    }
    const next=!this.data.connected
    this.setData({connected:next})
    if(next){
      this.updateOnce()
      this.timer=setInterval(()=>{this.updateOnce()},2000)
    }else{
      this.setData({lastSyncTime:'已断开'})
      if(this.timer){clearInterval(this.timer);this.timer=null}
    }
  },
  updateOnce(){
    const app = getApp()
    const deviceId = app.globalData.deviceId||''
    api.fetchRealtime(deviceId).then(res=>{
      const hr = res && res.health && res.health.heartRate ? res.health.heartRate : 0
      const stress = res && res.health && res.health.stress ? res.health.stress : 0
      const bloodOxygen = res && res.health && res.health.bloodOxygen ? res.health.bloodOxygen : 0
      const addr = res && res.location && res.location.address ? res.location.address : ''
      const t=new Date()
      const hh=(t.getHours()<10?('0'+t.getHours()):t.getHours())
      const mm=(t.getMinutes()<10?('0'+t.getMinutes()):t.getMinutes())
      const ss=(t.getSeconds()<10?('0'+t.getSeconds()):t.getSeconds())
      this.setData({
        heartRate:hr,
        stress:stress,
        bloodOxygen:bloodOxygen,
        location: addr || '未获取',
        lastSyncTime:hh+':'+mm+':'+ss
      })
    }).catch(err=>{
      console.error('获取数据失败:', err)
      if(err.code === 'NO_BASE_URL'){
        this.setData({connected:false})
        if(this.timer){clearInterval(this.timer);this.timer=null}
        config.checkConfig()
      }
    })
  }
})