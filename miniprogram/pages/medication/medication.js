const api = require('../../services/api.js')
const config = require('../../utils/config.js')
const http = require('../../services/http.js')
Page({
  data:{
    reminders:[],
    showForm:false,
    form:{ id:'', medicationName:'', quantity:'', time:'', enabled:true },
    statusBarHeight:20,
    contentTop:0
  },
  onShow(){ 
    // 如果没有配置服务器，直接使用模拟数据
    if(!http.hasBase()){
      console.log('ℹ️ 未配置服务器地址，使用本地模拟数据')
      this.loadReminders()
    } else {
      // 有服务器地址时，检查配置
      if(config.checkConfig()){
        this.loadReminders() 
      }
    }
  },
  onLoad(){
    const app=getApp();
    const info = wx.getSystemInfoSync()
    const status = app.globalData.statusBarHeight||20
    const third = Math.floor((info.windowHeight||600) * 0.33)
    this.setData({ statusBarHeight: status, contentTop: third })
  },
  goBack(){ wx.navigateBack({ delta:1 }) },
  loadReminders(){
    const app = getApp()
    const deviceId = app.globalData.deviceId||''
    api.fetchReminders(deviceId).then(list=>{
      this.setData({ reminders: list })
      // 如果没有配置服务器，提示使用模拟数据
      if(!http.hasBase()){
        console.log('ℹ️ 使用本地模拟数据（未配置服务器地址）')
      }
    }).catch(err=>{
      console.error('加载提醒失败:', err)
      if(err.code === 'NO_BASE_URL'){
        // 使用模拟数据，不显示错误
        console.log('ℹ️ 使用本地模拟数据')
      } else {
        wx.showToast({ title:'加载失败', icon:'none' })
      }
    })
  },
  toggle(e){
    const id=e.currentTarget.dataset.id
    const enabled=e.detail.value
    const app = getApp()
    const deviceId = app.globalData.deviceId||''
    api.updateReminderEnabled(deviceId, id, enabled).then(()=>{
      const list=this.data.reminders.map(r=>r.id===id?Object.assign({},r,{enabled}):r)
      this.setData({reminders:list})
    })
  },
  openCreate(){
    this.setData({ showForm:true, form:{ id:'', medicationName:'', quantity:'', time:'', enabled:true } })
  },
  openActions(e){
    const id=e.currentTarget.dataset.id
    const item=this.data.reminders.find(r=>r.id===id)
    wx.showActionSheet({ itemList:['编辑','删除'], success:res=>{
      if(res.tapIndex===0){ this.openEdit(item) } else if(res.tapIndex===1){ this.deleteReminder(id) }
    } })
  },
  openEdit(item){
    this.setData({ showForm:true, form:{ id:item.id, medicationName:item.medicationName, quantity:item.quantity, time:item.time, enabled:item.enabled } })
  },
  closeForm(){ this.setData({ showForm:false }) },
  onName(e){ this.setData({ form:Object.assign({},this.data.form,{ medicationName:e.detail.value }) }) },
  onQuantity(e){ this.setData({ form:Object.assign({},this.data.form,{ quantity:e.detail.value }) }) },
  onTime(e){ this.setData({ form:Object.assign({},this.data.form,{ time:e.detail.value }) }) },
  submitForm(){
    const app = getApp()
    const deviceId = app.globalData.deviceId||''
    const f=this.data.form
    if(!f.medicationName||!f.quantity||!/^\d{2}:\d{2}$/.test(f.time)){ wx.showToast({ title:'请完善信息', icon:'none' }); return }
    if(!f.id){
      const id=String(Date.now())
      const reminder=Object.assign({},f,{ id, createdAt:Date.now() })
      api.createReminder(deviceId, reminder).then(()=>{
        this.setData({ reminders:[].concat(this.data.reminders).concat([reminder]), showForm:false })
        wx.showToast({ title:'创建成功', icon:'success' })
      }).catch(err=>{
        console.error('创建失败:', err)
        wx.showToast({ title:'创建失败', icon:'none' })
      })
    }else{
      const reminder=Object.assign({},f)
      api.updateReminder(deviceId, reminder).then(()=>{
        const list=this.data.reminders.map(r=>r.id===reminder.id?reminder:r)
        this.setData({ reminders:list, showForm:false })
        wx.showToast({ title:'更新成功', icon:'success' })
      }).catch(err=>{
        console.error('更新失败:', err)
        wx.showToast({ title:'更新失败', icon:'none' })
      })
    }
  },
  deleteReminder(id){
    const app = getApp()
    const deviceId = app.globalData.deviceId||''
    api.deleteReminder(deviceId, id).then(()=>{
      const list=this.data.reminders.filter(r=>r.id!==id)
      this.setData({ reminders:list })
      wx.showToast({ title:'删除成功', icon:'success' })
    }).catch(err=>{
      console.error('删除失败:', err)
      wx.showToast({ title:'删除失败', icon:'none' })
    })
  }
})