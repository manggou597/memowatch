const http = require('./http.js')

// 本地存储的模拟数据（用于无后端服务器时）
const STORAGE_KEY = 'memowatch_mock_reminders'

// 获取本地存储的提醒数据
function getLocalReminders(){
  try{
    const data = wx.getStorageSync(STORAGE_KEY)
    return data || []
  }catch(e){
    return []
  }
}

// 保存提醒数据到本地存储
function saveLocalReminders(reminders){
  try{
    wx.setStorageSync(STORAGE_KEY, reminders)
  }catch(e){
    console.error('保存本地数据失败:', e)
  }
}

function fetchReminders(deviceId){
  if(!http.hasBase()){
    // 使用本地存储的模拟数据
    const localData = getLocalReminders()
    if(localData.length > 0){
      return Promise.resolve(localData)
    }
    // 如果没有本地数据，返回默认模拟数据
    const defaultData = [
      { id:'1', medicationName:'降压药', quantity:'1片', time:'08:00', enabled:true, createdAt:Date.now() },
      { id:'2', medicationName:'维生素', quantity:'2粒', time:'12:00', enabled:true, createdAt:Date.now() }
    ]
    saveLocalReminders(defaultData)
    return Promise.resolve(defaultData)
  }
  const qs = deviceId ? ('?deviceId='+encodeURIComponent(deviceId)) : ''
  return http.request('/api/medication-reminders'+qs, 'GET')
}

function createReminder(deviceId, reminder){
  if(!http.hasBase()){
    // 使用本地存储
    const reminders = getLocalReminders()
    reminders.push(reminder)
    saveLocalReminders(reminders)
    return Promise.resolve(reminder)
  }
  const body = Object.assign({}, reminder, { deviceId })
  return http.request('/api/medication-reminders', 'POST', body)
}

function updateReminder(deviceId, reminder){
  if(!http.hasBase()){
    // 使用本地存储
    const reminders = getLocalReminders()
    const index = reminders.findIndex(r => r.id === reminder.id)
    if(index !== -1){
      reminders[index] = reminder
      saveLocalReminders(reminders)
    }
    return Promise.resolve(reminder)
  }
  const body = Object.assign({}, reminder, { deviceId })
  return http.request('/api/medication-reminders/'+encodeURIComponent(reminder.id), 'PUT', body)
}

function updateReminderEnabled(deviceId, id, enabled){
  if(!http.hasBase()){
    // 使用本地存储
    const reminders = getLocalReminders()
    const index = reminders.findIndex(r => r.id === id)
    if(index !== -1){
      reminders[index].enabled = enabled
      saveLocalReminders(reminders)
    }
    return Promise.resolve({ id, enabled })
  }
  return http.request('/api/medication-reminders/'+encodeURIComponent(id)+'/enabled', 'PUT', { deviceId, enabled })
}

function deleteReminder(deviceId, id){
  if(!http.hasBase()){
    // 使用本地存储
    const reminders = getLocalReminders().filter(r => r.id !== id)
    saveLocalReminders(reminders)
    return Promise.resolve({ id })
  }
  const qs = deviceId ? ('?deviceId='+encodeURIComponent(deviceId)) : ''
  return http.request('/api/medication-reminders/'+encodeURIComponent(id)+qs, 'DELETE')
}
function fetchRealtime(deviceId){
  if(!http.hasBase()){
    const hr = Math.floor(Math.random()*40)+60
    const stress = Math.floor(Math.random()*40)+20
    const bloodOxygen = Math.floor(Math.random()*5)+95
    const lat = 39.9042+(Math.random()-0.5)*0.01
    const lng = 116.4074+(Math.random()-0.5)*0.01
    return Promise.resolve({
      health:{ heartRate:hr, stress:stress, bloodOxygen:bloodOxygen, timestamp:Date.now() },
      location:{ latitude:lat, longitude:lng, timestamp:Date.now(), address:'北京市朝阳区' },
      deviceId: deviceId||'',
      syncTime: Date.now()
    })
  }
  const qs = deviceId ? ('?deviceId='+encodeURIComponent(deviceId)) : ''
  return http.request('/api/realtime'+qs, 'GET')
}
module.exports = { fetchReminders, createReminder, updateReminder, updateReminderEnabled, deleteReminder, fetchRealtime }