Page({
  data:{ 
    deviceId:'', 
    baseURL:'', 
    statusBarHeight:20,
    elderName:'',
    elderAge:'',
    emergencyContact:''
  },
  onLoad(){
    const app = getApp()
    const status = app.globalData.statusBarHeight||20
    // 加载老人信息
    let elderInfo = {}
    try{
      elderInfo = wx.getStorageSync('elderInfo') || {}
    }catch(e){
      console.error('加载老人信息失败:', e)
    }
    this.setData({ 
      deviceId: app.globalData.deviceId||'', 
      baseURL: app.globalData.baseURL||'', 
      statusBarHeight: status,
      elderName: elderInfo.name || '',
      elderAge: elderInfo.age || '',
      emergencyContact: elderInfo.emergencyContact || ''
    })
  },
  onElderName(e){ 
    this.setData({ elderName: e.detail.value }) 
  },
  onElderAge(e){ 
    this.setData({ elderAge: e.detail.value }) 
  },
  onEmergencyContact(e){ 
    this.setData({ emergencyContact: e.detail.value }) 
  },
  onDeviceId(e){ 
    this.setData({ deviceId: e.detail.value }) 
  },
  onBaseURL(e){ 
    this.setData({ baseURL: e.detail.value }) 
  },
  save(){
    const app = getApp()
    const deviceId = this.data.deviceId.trim()
    const baseURL = this.data.baseURL.trim()
    
    // 验证配置
    if(!deviceId){
      wx.showToast({ title:'请输入设备ID', icon:'none' })
      return
    }
    
    if(!baseURL){
      wx.showToast({ title:'请输入接口地址', icon:'none' })
      return
    }
    
    // 验证 URL 格式
    try{
      new URL(baseURL)
    }catch(e){
      wx.showToast({ title:'接口地址格式不正确', icon:'none' })
      return
    }
    
    // 保存配置
    app.globalData.deviceId = deviceId
    app.globalData.baseURL = baseURL
    try{ 
      wx.setStorageSync('deviceId', deviceId)
      wx.setStorageSync('baseURL', baseURL) 
      wx.showToast({ title:'已保存', icon:'success' })
    }catch(e){
      console.error('保存失败:', e)
      wx.showToast({ title:'保存失败', icon:'none' })
    }
  },
  // 扫描手表二维码绑定
  scanWatchQR(){
    wx.scanCode({
      scanType:['qrCode'],
      success:res=>{
        try{
          const data = JSON.parse(res.result)
          const deviceId = data.deviceId || data.id || ''
          if(deviceId){
            const app = getApp()
            app.globalData.deviceId = deviceId
            this.setData({ deviceId:deviceId })
            try{ 
              wx.setStorageSync('deviceId', deviceId)
              wx.showToast({ title:'绑定成功', icon:'success' })
            }catch(e){
              console.error('保存失败:', e)
              wx.showToast({ title:'绑定失败', icon:'none' })
            }
          }else{
            wx.showToast({ title:'二维码格式不正确', icon:'none' })
          }
        }catch(e){
          wx.showToast({ title:'二维码解析失败', icon:'none' })
        }
      },
      fail: err => {
        console.error('扫码失败:', err)
        wx.showToast({ title:'扫码失败', icon:'none' })
      }
    })
  },
  // 保存老人信息
  saveElderInfo(){
    const name = this.data.elderName.trim()
    const age = this.data.elderAge.trim()
    const contact = this.data.emergencyContact.trim()
    
    if(!name){
      wx.showToast({ title:'请输入老人姓名', icon:'none' })
      return
    }
    if(!age || isNaN(age) || age < 0 || age > 150){
      wx.showToast({ title:'请输入有效年龄', icon:'none' })
      return
    }
    if(!contact || !/^1[3-9]\d{9}$/.test(contact)){
      wx.showToast({ title:'请输入有效手机号', icon:'none' })
      return
    }
    
    const elderInfo = {
      name: name,
      age: parseInt(age),
      emergencyContact: contact,
      bindTime: Date.now()
    }
    
    try{
      wx.setStorageSync('elderInfo', elderInfo)
      const app = getApp()
      app.globalData.elderInfo = elderInfo
      wx.showToast({ title:'保存成功', icon:'success' })
    }catch(e){
      console.error('保存失败:', e)
      wx.showToast({ title:'保存失败', icon:'none' })
    }
  },
  goBack(){ wx.navigateBack({ delta:1 }) }
})